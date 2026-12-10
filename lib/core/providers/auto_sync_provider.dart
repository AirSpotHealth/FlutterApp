import 'dart:async';

import 'package:airspothealth/core/providers/auto_sync_preference_provider.dart';
import 'package:airspothealth/core/providers/isar_service_provider.dart';
import 'package:airspothealth/core/services/cloud_sync_access.dart';
import 'package:airspothealth/core/services/isar_service.dart';
import 'package:airspothealth/core/services/supabase_service.dart';
import 'package:airspothealth/core/services/sync_service.dart';
import 'package:airspothealth/features/device_graph/models/graph_data_duration.dart';
import 'package:airspothealth/features/device_graph/providers/device_history_data_request_provider.dart';
import 'package:airspothealth/features/device_settings/models/progress_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'auto_sync_provider.g.dart';

/// Per-device sync status shown on device cards and the sync page.
enum SyncStatus { idle, syncing, success, error }

class DeviceSyncState {
  final SyncStatus status;
  final DateTime? lastSyncTime;
  final int unsyncedCount;
  final String? errorMessage;

  const DeviceSyncState({
    this.status = SyncStatus.idle,
    this.lastSyncTime,
    this.unsyncedCount = 0,
    this.errorMessage,
  });

  DeviceSyncState copyWith({
    SyncStatus? status,
    String? errorMessage,
  }) {
    return DeviceSyncState(
      status: status ?? this.status,
      lastSyncTime: lastSyncTime,
      unsyncedCount: unsyncedCount,
      errorMessage: errorMessage,
    );
  }
}

/// Global auto-sync state — holds per-device sync states.
class AutoSyncState {
  final Map<String, DeviceSyncState> deviceStates;

  const AutoSyncState({this.deviceStates = const {}});

  DeviceSyncState getDeviceState(String serialNumber) {
    return deviceStates[serialNumber] ?? const DeviceSyncState();
  }

  AutoSyncState copyWithDevice(
      String serialNumber, DeviceSyncState deviceState) {
    return AutoSyncState(
      deviceStates: {...deviceStates, serialNumber: deviceState},
    );
  }
}

/// Global provider for auto-sync. Lives for the lifetime of the app.

@Riverpod(name: 'autoSyncProvider', keepAlive: true)
class AutoSyncNotifier extends _$AutoSyncNotifier {
  AutoSyncNotifier({SupabaseService? account, SyncService? sync})
      : _supabaseService = account ?? SupabaseService(),
        _syncService = sync ?? SyncService();

  final SupabaseService _supabaseService;
  final SyncService _syncService;

  /// Cooldown timers per device to avoid hammering the API.
  final Map<String, Timer> _debounceTimers = {};

  /// Track which devices are currently syncing.
  final Set<String> _activeSyncs = {};

  /// Cooldown duration between syncs per device.
  static const _syncCooldown = Duration(seconds: 30);

  @override
  AutoSyncState build() {
    ref.onDispose(() {
      for (final timer in _debounceTimers.values) {
        timer.cancel();
      }
      _debounceTimers.clear();
    });
    return const AutoSyncState();
  }

  /// Called after new data is saved to Isar.
  /// [serialNumber] is the hardware serial number (cloud device_id).
  /// [deviceName] is the BLE advertised name.
  /// [deviceAlias] is the user-defined alias.
  void triggerSync({
    required String serialNumber,
    required String bleDeviceId,
    String? deviceName,
    String? deviceAlias,
  }) {
    // Gate checks
    final userId = _supabaseService.currentUser?.id;
    if (userId == null) return;
    if (!CloudSyncAccess.enabled) return;
    if (!ref.read(autoSyncPreferenceProvider)) return; // User toggle
    if (_activeSyncs.contains(serialNumber)) return;

    // Debounce: cancel existing timer and start a new one
    _debounceTimers[serialNumber]?.cancel();
    _debounceTimers[serialNumber] = Timer(_syncCooldown, () {
      _debounceTimers.remove(serialNumber);
      if (_supabaseService.currentUser?.id != userId ||
          !CloudSyncAccess.enabled ||
          !ref.read(autoSyncPreferenceProvider)) {
        return;
      }
      _performSync(
        serialNumber: serialNumber,
        bleDeviceId: bleDeviceId,
        deviceName: deviceName,
        deviceAlias: deviceAlias,
      );
    });

    debugPrint(
        'AutoSync: Scheduled sync for $serialNumber in ${_syncCooldown.inSeconds}s');
  }

  /// Immediately sync a device (used by manual "Sync Now" button).
  /// When [bleDeviceId] is provided, fetches history from the BLE device
  /// day by day before uploading, to get stored data off the device.
  Future<void> syncNow({
    required String serialNumber,
    required String bleDeviceId,
    String? deviceName,
    String? deviceAlias,
    int numDays = 7,
  }) async {
    _debounceTimers.remove(serialNumber)?.cancel();
    await _performSync(
      serialNumber: serialNumber,
      deviceName: deviceName,
      deviceAlias: deviceAlias,
      bleDeviceId: bleDeviceId,
      numDays: numDays,
    );
  }

  Future<void> _performSync({
    required String serialNumber,
    required String bleDeviceId,
    String? deviceName,
    String? deviceAlias,
    int numDays = 0,
  }) async {
    if (!CloudSyncAccess.enabled) return;
    final userId = _supabaseService.currentUser?.id;
    if (userId == null || !_activeSyncs.add(serialNumber)) return;

    state = state.copyWithDevice(
      serialNumber,
      state.getDeviceState(serialNumber).copyWith(
            status: SyncStatus.syncing,
          ),
    );

    try {
      await _supabaseService.claimDevice(
        serialNumber,
        deviceName: deviceName,
        deviceAlias: deviceAlias,
      );

      if (numDays > 0) {
        await _fetchHistoryChunked(
          bleDeviceId: bleDeviceId,
          serialNumber: serialNumber,
          numDays: numDays,
          userId: userId,
        );
      }

      if (!_canContinue(userId)) return;
      await _syncService.syncData(
          targetDeviceId: serialNumber, sourceDeviceId: bleDeviceId);

      if (!_canContinue(userId)) return;
      final lastSync = await _syncService.getLastSyncedDate(serialNumber);

      if (!ref.mounted) return;
      final unsyncedCount = await _getUnsyncedCount(bleDeviceId);
      if (!_canContinue(userId)) return;

      state = state.copyWithDevice(
        serialNumber,
        DeviceSyncState(
          status: SyncStatus.success,
          lastSyncTime: lastSync,
          unsyncedCount: unsyncedCount,
        ),
      );

      debugPrint('AutoSync: Completed sync for $serialNumber');
    } catch (e) {
      if (!_canContinue(userId)) return;
      // Update state: error
      state = state.copyWithDevice(
        serialNumber,
        state.getDeviceState(serialNumber).copyWith(
              status: SyncStatus.error,
              errorMessage: e.toString(),
            ),
      );
      debugPrint('AutoSync: Failed sync for $serialNumber: $e');
    } finally {
      _activeSyncs.remove(serialNumber);
      if (ref.mounted && !_canContinue(userId)) {
        state = state.copyWithDevice(serialNumber, const DeviceSyncState());
      }
    }
  }

  bool _canContinue(String userId) =>
      ref.mounted &&
      CloudSyncAccess.enabled &&
      _supabaseService.currentUser?.id == userId;

  /// Fetch BLE history day by day, waiting for each day to complete
  /// before moving to the next. This avoids memory crashes from
  /// requesting too many pages at once.
  Future<void> _fetchHistoryChunked({
    required String bleDeviceId,
    required String serialNumber,
    required int numDays,
    required String userId,
  }) async {
    final now = DateTime.now();

    for (int i = 0; i < numDays; i++) {
      if (!_canContinue(userId)) return;
      final dayDate = now.subtract(Duration(days: i));
      final dayStart = DateTime(dayDate.year, dayDate.month, dayDate.day);
      final dayEnd = i == 0
          ? now
          : DateTime(dayDate.year, dayDate.month, dayDate.day, 23, 59, 59);

      final dayDuration = GraphDataDuration.custom(
        DateTimeRange(start: dayStart, end: dayEnd),
      );

      final dayLabel = i == 0
          ? 'Today'
          : i == 1
              ? 'Yesterday'
              : '${dayDate.day}/${dayDate.month}';

      debugPrint('ChunkedSync: Fetching $dayLabel (${i + 1}/$numDays)');

      try {
        // Request history for this single day
        final historyNotifier =
            ref.read(deviceHistoryDataRequestProvider(bleDeviceId).notifier);
        final result = await historyNotifier
            .requestForRange(dayDuration)
            .timeout(const Duration(minutes: 5));
        if (!_canContinue(userId)) return;
        if (result is AsyncFailure<void>) {
          throw StateError('History fetch failed: ${result.error}');
        }

        // Upload the data fetched so far
        await _syncService.syncData(
            targetDeviceId: serialNumber, sourceDeviceId: bleDeviceId);

        debugPrint('ChunkedSync: $dayLabel complete');
      } catch (e) {
        debugPrint('ChunkedSync: $dayLabel failed: $e');
        // Continue to next day instead of aborting
      }
    }
  }

  Future<int> _getUnsyncedCount(String bleDeviceId) async {
    try {
      return await ref.read(isarServiceProvider).countUnsynced(bleDeviceId);
    } catch (e) {
      return 0;
    }
  }
}

/// Watch a single device without rebuilding on other devices' uploads.
@riverpod
DeviceSyncState deviceSyncState(Ref ref, String serialNumber) {
  return ref.watch(
      autoSyncProvider.select((state) => state.getDeviceState(serialNumber)));
}
