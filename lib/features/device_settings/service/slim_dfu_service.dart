import 'firmware_update_log.dart';
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:mcumgr_flutter/mcumgr_flutter.dart';
import 'package:mcumgr_flutter/models/firmware_upgrade_mode.dart';

import 'slim_firmware_image.dart';

enum SlimDfuFailure {
  rolledBack,
  previousImageActive,
  unconfirmed,
  unavailable
}

class SlimDfuException implements Exception {
  const SlimDfuException(this.failure);
  final SlimDfuFailure failure;

  @override
  String toString() => switch (failure) {
        SlimDfuFailure.rolledBack =>
          'The trial firmware rolled back to the previous image.',
        SlimDfuFailure.previousImageActive =>
          'The previous firmware is still active; the update was not installed.',
        SlimDfuFailure.unconfirmed =>
          'The target firmware started but did not pass device confirmation.',
        SlimDfuFailure.unavailable =>
          'Could not read the running firmware after reboot; installation is unverified.',
      };
}

/// SMP owns the BLE connection until the expected image is active and confirmed.
class SlimDfuService {
  static Future<bool> upload({
    required String deviceId,
    required SlimFirmwareImage firmware,
    required void Function(double) onProgress,
    required void Function(String) onStatus,
    // Recovery reads image state only; it must never upload or reboot.
    bool verifyOnly = false,
    void Function(String, Map<String, Object?>)? onDiagnostic,
    UpdateManagerFactory? factory,
    Duration timeout = const Duration(minutes: 10),
    Duration confirmationTimeout = const Duration(seconds: 150),
    Duration pollInterval = const Duration(seconds: 2),
  }) async {
    final manager = await (factory ?? FirmwareUpdateManagerFactory())
        .getUpdateManager(deviceId)
        .timeout(const Duration(seconds: 30));
    final subscriptions = <StreamSubscription>[];
    var completed = false;
    var rebootRequested = false;
    Completer<void>? pendingResult;
    try {
      final states = manager.setup();
      void logImages(List<ImageSlot>? slots) =>
          onDiagnostic?.call('image_state', {
            'images': slots
                ?.map((s) => {
                      'image': s.image,
                      'slot': s.slot,
                      'version': s.version,
                      'active': s.active,
                      'confirmed': s.confirmed,
                      'pending': s.pending,
                      'hash': s.hash
                          .map((b) => b.toRadixString(16).padLeft(2, '0'))
                          .join(),
                    })
                .toList(),
          });
      bool matches(ImageSlot slot) =>
          slot.image == 0 &&
          slot.active &&
          slot.confirmed &&
          listEquals(slot.hash, firmware.hash);
      onStatus('Checking installed image...');
      final before = verifyOnly
          ? null
          : await manager.readImageList().timeout(const Duration(seconds: 20));
      if (before != null) logImages(before);
      if (before?.any(matches) == true) {
        completed = true;
        return true; // Already current: do not claim an upload occurred.
      }
      if (!verifyOnly) {
        final result = Completer<void>();
        pendingResult = result;
        // Attach an error handler immediately, including errors emitted while update() starts.
        final finished = result.future.timeout(timeout);
        unawaited(finished.catchError((Object _) {}));
        subscriptions.add(manager.progressStream.listen((progress) {
          if (progress.imageSize > 0) {
            onProgress(progress.bytesSent / progress.imageSize);
          }
        }, onError: (Object error) {
          if (!result.isCompleted) result.completeError(error);
        }));
        subscriptions.add(states.listen((state) {
          onDiagnostic?.call('native_state', {'state': state.toString()});
          switch (state) {
            case FirmwareUpgradeState.upload:
              onStatus('Uploading firmware...');
            case FirmwareUpgradeState.validate:
              onStatus('Validating image...');
            case FirmwareUpgradeState.test:
              onStatus('Preparing test boot...');
            case FirmwareUpgradeState.reset:
              rebootRequested = true;
              onStatus('Rebooting; waiting for the device to reconnect...');
            case FirmwareUpgradeState.confirm:
              onStatus('Confirming running image...');
            case FirmwareUpgradeState.success:
              if (!result.isCompleted) result.complete();
            default:
              break;
          }
        }, onError: (Object error) {
          if (!result.isCompleted) result.completeError(error);
        }, onDone: () {
          if (!result.isCompleted) {
            result.completeError(
                StateError('Firmware update ended before completion'));
          }
        }));
        try {
          await manager.update(
            [Image(data: firmware.bytes, image: 0)],
            configuration: const FirmwareUpgradeConfiguration(
              firmwareUpgradeMode: FirmwareUpgradeMode.testOnly,
              // Slim confirms itself after startup and a healthy sensor sample.
              // Reconnect immediately; the bounded poll below waits for confirmation.
              estimatedSwapTime: Duration.zero,
              eraseAppSettings: false,
              pipelineDepth: 1,
            ),
          ).timeout(timeout);
          await finished;
        } catch (error) {
          onDiagnostic?.call(
              'native_error', FirmwareUpdateLog.errorDetails(error));
          // A native reconnect can time out while Slim is still starting.
          // Only after reset may read-only verification recover the update;
          // upload/validation errors must still fail immediately.
          if (!rebootRequested) rethrow;
        }
      }
      onStatus('Reconnecting to Slim and checking its sensors…');
      final verificationClock = Stopwatch()..start();
      var sawTargetActive = false;
      ImageSlot? lastActive;
      final previous =
          before?.where((slot) => slot.image == 0 && slot.active).firstOrNull;
      do {
        var readSucceeded = false;
        final remaining = confirmationTimeout - verificationClock.elapsed;
        final readBudget =
            Duration(milliseconds: remaining.inMilliseconds.clamp(1, 20000));
        try {
          final slots = await manager.readImageList().timeout(readBudget);
          logImages(slots);
          readSucceeded = true;
          lastActive = slots
              ?.where((slot) => slot.image == 0 && slot.active)
              .firstOrNull;
          sawTargetActive |=
              lastActive != null && listEquals(lastActive.hash, firmware.hash);
          if (slots?.any(matches) == true) {
            completed = true;
            return verifyOnly;
          }
        } catch (error) {
          // BLE may disappear during image swap, startup, or rollback.
          // A failed read is never proof of success.
          onDiagnostic?.call(
              'image_read_error', FirmwareUpdateLog.errorDetails(error));
          debugPrint("Slim post-reboot image check: $error");
          onStatus('Reconnecting to Slim… Keep it powered and nearby.');
        }
        if (readSucceeded) {
          // Once the trial was observed, a confirmed previous image proves
          // rollback. Do not make the customer wait out the remaining timer.
          if (sawTargetActive &&
              lastActive?.confirmed == true &&
              previous != null &&
              listEquals(lastActive!.hash, previous.hash) &&
              !listEquals(lastActive.hash, firmware.hash)) {
            throw const SlimDfuException(SlimDfuFailure.rolledBack);
          }
          final secondsLeft =
              (confirmationTimeout - verificationClock.elapsed).inSeconds;
          onStatus(lastActive != null &&
                  listEquals(lastActive.hash, firmware.hash)
              ? 'Checking Slim’s sensors… ${secondsLeft.clamp(0, confirmationTimeout.inSeconds)} seconds remaining.'
              : 'Waiting for Slim to restart… Keep it powered and nearby.');
        }
        final waitBudget = confirmationTimeout - verificationClock.elapsed;
        if (waitBudget > Duration.zero) {
          await Future<void>.delayed(
              pollInterval < waitBudget ? pollInterval : waitBudget);
        }
      } while (verificationClock.elapsed < confirmationTimeout);
      final previousActive = lastActive != null &&
          (verifyOnly ||
              (previous != null &&
                  listEquals(lastActive.hash, previous.hash))) &&
          !listEquals(lastActive.hash, firmware.hash);
      throw SlimDfuException(previousActive
          ? (sawTargetActive
              ? SlimDfuFailure.rolledBack
              : SlimDfuFailure.previousImageActive)
          : lastActive != null && listEquals(lastActive.hash, firmware.hash)
              ? SlimDfuFailure.unconfirmed
              : SlimDfuFailure.unavailable);
    } finally {
      if (pendingResult != null && !pendingResult.isCompleted) {
        pendingResult.complete();
      }
      if (!completed && !verifyOnly) {
        try {
          await manager.cancel().timeout(const Duration(seconds: 5));
        } catch (_) {
          // Preserve the original error while still releasing the native manager.
        }
      }
      for (final subscription in subscriptions) {
        await subscription.cancel();
      }
      try {
        await manager.kill().timeout(const Duration(seconds: 5));
      } catch (error) {
        debugPrint('SlimDfu cleanup: $error');
      }
    }
  }
}
