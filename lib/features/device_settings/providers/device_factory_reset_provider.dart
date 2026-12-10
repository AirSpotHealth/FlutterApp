import 'package:airspothealth/core/services/device_repository.dart';
import 'dart:async';
import '../service/firmware_update_log.dart';
import 'package:airspothealth/core/utils/user_facing_error.dart';
import 'package:airspothealth/features/device_graph/providers/device_history_data_request_provider.dart';
import 'package:airspothealth/core/services/history_coverage_service.dart';
import 'package:airspothealth/core/models/device_model.dart';
import 'package:airspothealth/core/services/ble_communicator_service.dart';
import 'package:airspothealth/features/device_settings/service/slim_factory_reset.dart';
import 'package:airspothealth/core/models/device_data.dart';
import 'package:airspothealth/core/models/device_settings.dart';
import 'package:airspothealth/core/providers/ble_device_communication_provider.dart';
import 'package:airspothealth/core/providers/ble_saved_devices_provider.dart';
import 'package:airspothealth/core/providers/isar_service_provider.dart';
import 'package:airspothealth/core/utils/device_cmd_utils.dart';
import 'package:airspothealth/features/add_device/providers/ble_device_connection_provider.dart';
import 'package:airspothealth/features/device_settings/models/progress_model.dart';
import 'package:isar_plus/isar_plus.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'device_factory_reset_provider.g.dart';

@Riverpod(name: 'deviceFactoryResetProvider', keepAlive: true)
class DeviceFactoryResetNotifier extends _$DeviceFactoryResetNotifier {
  String get deviceId => arg;

  @override
  AsyncProgressValue build(String arg) {
    return AsyncNone();
  }

  Future<void> factoryResetDevice() async {
    if (state is AsyncInProgress) return;
    state = AsyncInProgress(0.0, message: 'Resetting device....');
    final log = FirmwareUpdateLog.instance;
    final logId = log.start(deviceId, {'operation': 'factory_reset'});

    if (!ref.read(bleDeviceConnectionProvider(deviceId).notifier).isConnected) {
      log.record(logId, 'failed', {'detail': 'Device is not connected'});
      state = AsyncFailure('Device is not connected');
      return;
    }

    try {
      final communicator =
          BleCommunicatorService.instance.communicator(deviceId);
      final model = ref
          .read(bleSavedDevicesProvider.notifier)
          .getDeviceById(deviceId)
          ?.deviceModel;
      if (communicator.isSlimDevice || model == DeviceModel.airspotSlim) {
        final version = ref
                .read(bleSavedDevicesProvider.notifier)
                .getDeviceById(deviceId)
                ?.firmwareVersion ??
            '';
        log.record(logId, 'device', {'firmware_version': version});
        if (!SlimFactoryReset.supported(version)) {
          throw StateError(
              'Update Slim firmware to 0.19.2 or later for a complete factory reset and power-off.');
        }
        await SlimFactoryReset.run(
          responses: communicator.dataStream,
          send: () {
            log.record(
                logId, 'reset_request', {'command': 'FA', 'payload_length': 0});
            return communicator.sendCommand(DeviceCmdUtils.slimFactoryReset());
          },
        );
      } else if (model == DeviceModel.airspotScreen) {
        // Screen retains its existing write-completion reset flow.
        await ref
            .read(bleDeviceCommunicationProvider(deviceId).notifier)
            .sendCommand(DeviceCmdUtils.factoryReset());
      } else {
        throw StateError(
            'Wait for the device model to be identified before resetting.');
      }
      if ((communicator.isSlimDevice || model == DeviceModel.airspotSlim) &&
          ref.read(deviceHistoryDataRequestProvider(deviceId).exists)) {
        ref.read(deviceHistoryDataRequestProvider(deviceId).notifier).clear();
      }
      ref.read(bleSavedDevicesProvider.notifier).resetDeviceFetchTime(deviceId);
      ref.read(isarServiceProvider).write((isar) {
        isar.deviceSettings.where().deviceIdEqualTo(deviceId).deleteAll();
        isar.deviceDatas.where().deviceIdEqualTo(deviceId).deleteAll();
        HistoryCoverageService.clearDevice(isar, deviceId);
      });
      log.record(logId, 'success');
      ref.read(deviceRepositoryProvider(deviceId)).invalidateWindow();
      state = AsyncSuccess(true);
    } catch (error) {
      log.record(logId, 'failed', FirmwareUpdateLog.errorDetails(error));
      state = AsyncFailure(error is TimeoutException
          ? 'Reset was not confirmed. Keep your saved readings until we can check the device. Reconnect and share the log with support before trying again.'
          : userErrorMessage(error,
              fallback:
                  'Device settings could not be reset. Reconnect to your device and try again.'));
    }
  }

  void setProgress(double progress) {
    state = AsyncInProgress(progress, message: 'Resetting device....');
  }
}
