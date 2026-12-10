import 'dart:io';

import 'package:airspothealth/core/models/ble_device.dart';
import 'package:airspothealth/core/models/device_data.dart';
import 'package:airspothealth/core/models/device_model.dart';
import 'package:airspothealth/core/protocol/live_reading.dart';
import 'package:airspothealth/core/providers/ble_device_communication_provider.dart';
import 'package:airspothealth/core/providers/ble_saved_devices_provider.dart';
import 'package:airspothealth/core/providers/device_settings_provider.dart';
import 'package:airspothealth/core/services/notification_service.dart';
import 'package:airspothealth/core/services/widget_service.dart';
import 'package:airspothealth/core/utils/app_utils.dart';
import 'package:airspothealth/core/utils/device_cmd_utils.dart';
import 'package:airspothealth/features/device_graph/providers/ble_device_provider.dart';
import 'package:airspothealth/features/device_graph/providers/device_history_data_request_provider.dart';
import 'package:airspothealth/features/device_settings/models/native_asc_state.dart';
import 'package:airspothealth/features/device_settings/models/progress_model.dart';
import 'package:airspothealth/features/device_settings/providers/ble_device_version_provider.dart';
import 'package:airspothealth/features/device_settings/providers/device_asc_data_provider.dart';
import 'package:airspothealth/features/device_settings/providers/device_asc_day_count_provider.dart';
import 'package:airspothealth/features/device_settings/providers/device_data_download_provider.dart';
import 'package:airspothealth/features/device_settings/providers/device_data_dump_provider.dart';
import 'package:airspothealth/features/device_settings/providers/device_data_erase_provider.dart';
import 'package:airspothealth/features/device_settings/providers/device_reset_sensor_provider.dart';
import 'package:airspothealth/features/device_settings/providers/device_variant_provider.dart';
import 'package:airspothealth/features/device_settings/providers/initial_settling_provider.dart';
import 'package:airspothealth/features/device_settings/providers/native_asc_provider.dart';
import 'package:airspothealth/features/device_settings/providers/populate_fake_data_provider.dart';
import 'package:airspothealth/features/device_settings/providers/recalibration_time_provider.dart';
import 'package:airspothealth/features/device_settings/providers/sensor_configuration_provider.dart';
import 'package:airspothealth/features/device_settings/providers/slim_settling_provider.dart';
import 'package:airspothealth/features/devices/providers/device_battery_level_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../protocol/device_reply_decoder.dart';
import '../protocol/history_reply.dart';
import '../protocol/initial_settings_reply.dart';
import 'device_repository.dart';

/// BLE data utils class to handle BLE data operations
/// This class provides methods to handle BLE data operations.
class BleDataService {
  /// Converts bytes to hex string
  static String? bytesToHexStr(List<int>? bytes) =>
      bytes?.map((byt) => byt.toRadixString(16).padLeft(2, '0')).join();

  /// Parses the response command based on device ID and data
  static LiveReading? parseResponseCommand(
    Ref ref,
    BleDevice bleDevice,
    List<int> data,
  ) {
    if (data.length < 6) return null;

    if (data[2] == 0x38 && bleDevice.deviceModel == DeviceModel.airspotSlim) {
      if (ref.read(nativeAscProvider(bleDevice.deviceId).exists)) {
        ref.read(nativeAscProvider(bleDevice.deviceId).notifier).receive(data);
      }
      return null;
    }
    if (data[2] == 0x3a && bleDevice.deviceModel == DeviceModel.airspotSlim) {
      if (ref.read(deviceSensorResetProvider(bleDevice.deviceId).exists)) {
        ref
            .read(deviceSensorResetProvider(bleDevice.deviceId).notifier)
            .receiveNativeReset(data);
      }
      return null;
    }
    if (data[2] == 0x3c && bleDevice.deviceModel == DeviceModel.airspotSlim) {
      final provider = slimSettlingProvider(bleDevice.deviceId);
      if (ref.read(provider.exists)) ref.read(provider.notifier).receive(data);
      return null;
    }
    if (data[2] == 0x3e && bleDevice.deviceModel == DeviceModel.airspotSlim) {
      final provider = initialSettlingProvider(bleDevice.deviceId);
      if (ref.read(provider.exists)) ref.read(provider.notifier).receive(data);
      return null;
    }
    // Exclusive operations can receive additional extension replies directly.
    final responseCommand = ResponseCommand.tryFromValue(data[2]);
    if (responseCommand == null) return null;
    final slim = bleDevice.deviceModel == DeviceModel.airspotSlim;
    final parser = DeviceReplyDecoder(
        slim: slim,
        legacyScreen: responseCommand == ResponseCommand.getCo2History &&
            !slim &&
            !AppUtils.isNewFirmwareVersion(bleDevice.firmwareVersion));
    final deviceId = bleDevice.deviceId;

    switch (responseCommand) {
      case ResponseCommand.co2Value:
        return LiveReading.decode(data, DateTime.now());
      case ResponseCommand.recalibrationTime:
        final value = parser.parseRecalibrationTime(data);
        ref
            .read(recalibrationTimeProvider(deviceId).notifier)
            .setRecalibrationTime(value);
        break;
      case ResponseCommand.setCalibrationMode:
        if (bleDevice.deviceModel == DeviceModel.airspotSlim) {
          if (data[4] == 0xff) {
            ref
                .read(recalibrationTimeProvider(deviceId).notifier)
                .setRecalibrationFailed(
                    'Could not save auto-calibration setting.');
          }
          ref
              .read(bleDeviceCommunicationProvider(deviceId).notifier)
              .sendCommand(DeviceCmdUtils.getInitialData());
          ref
              .read(bleDeviceCommunicationProvider(deviceId).notifier)
              .sendCommand(DeviceCmdUtils.getAscDayCount());
        }
        break;
      case ResponseCommand.calibrateSensors:
        final value = parser.parseCalibrateSensors(data);
        if (parser.isCalibrationFailure(data)) {
          ref
              .read(recalibrationTimeProvider(deviceId).notifier)
              .setRecalibrationFailed(
                  'Calibration failed. Check the device and retry.');
          ref
              .read(bleDeviceCommunicationProvider(deviceId).notifier)
              .sendCommand(DeviceCmdUtils.getInitialData());
          break;
        }
        // If value is an int (not bool), it's the calibration done message
        if (value != null) {
          ref
              .read(recalibrationTimeProvider(deviceId).notifier)
              .setRecalibrationDone(value);
          if (bleDevice.deviceModel == DeviceModel.airspotSlim &&
              NativeAscState.supported(bleDevice.firmwareVersion) &&
              ref.read(nativeAscProvider(deviceId).exists)) {
            ref.read(nativeAscProvider(deviceId).notifier).refresh();
          }
        }
        break;
      case ResponseCommand.recalibrationConfirm:
        final value = parser.parseRecalibrationConfirm(data);
        if (value != null) {
          ref
              .read(recalibrationTimeProvider(deviceId).notifier)
              .setRecalibrationDone(value);
          if (bleDevice.deviceModel == DeviceModel.airspotSlim &&
              NativeAscState.supported(bleDevice.firmwareVersion) &&
              ref.read(nativeAscProvider(deviceId).exists)) {
            ref.read(nativeAscProvider(deviceId).notifier).refresh();
          }
        }
        break;
      case ResponseCommand.firmwareVersion:
        ref.read(deviceRepositoryProvider(deviceId)).updateDevice((device) =>
            device.copyWith(firmwareVersion: parser.parseText(data)));
        ref.read(bleSavedDevicesProvider.notifier).reloadDevices();
        ref.invalidate(bleDeviceProvider(deviceId));
        ref.invalidate(bleDeviceVersionProvider(deviceId));
        break;
      case ResponseCommand.initialData:
        if (data.length < 14) return null;
        ref
            .read(deviceRepositoryProvider(deviceId))
            .applySettings(InitialSettingsReply(data));
        ref.invalidate(deviceSettingsProvider(deviceId));
        break;
      case ResponseCommand.getAlias:
        ref.read(deviceRepositoryProvider(deviceId)).updateDevice(
            (device) => device.copyWith(alias: parser.parseText(data)));
        ref.invalidate(bleSavedDevicesProvider);
        // Update widget device list with the new alias
        WidgetService().refreshDeviceList();
        break;
      case ResponseCommand.dataEraseDone:
        if (bleDevice.deviceModel == DeviceModel.airspotSlim &&
            ref.read(deviceHistoryDataRequestProvider(deviceId).exists)) {
          ref.read(deviceHistoryDataRequestProvider(deviceId).notifier).clear();
        }
        ref.read(deviceRepositoryProvider(deviceId)).clearHistory();
        ref.read(deviceDataEraseProvider(deviceId).notifier).setSuccess();
        break;
      case ResponseCommand.batteryLevel:
        final battery = parser.parseBatteryLevel(data);
        final previous = ref.read(deviceBatteryLevelProvider(deviceId));
        ref
            .read(deviceBatteryLevelProvider(deviceId).notifier)
            .updateBatteryLevel(battery);
        if (Platform.isIOS) {
          final model = bleDevice.deviceModel ??
              DeviceModel.fromDeviceName(bleDevice.name);
          if (battery.startedChargingAfter(previous, model)) {
            final alias = bleDevice.alias?.trim() ?? '';
            NotificationService.setChargingAlert(deviceId,
                deviceName: alias.isNotEmpty ? alias : bleDevice.name);
          } else if (!battery.batteryCharging &&
              (previous.batteryCharging || previous.level == null)) {
            NotificationService.setChargingAlert(deviceId);
          }
        }
        break;
      case ResponseCommand.lowBatteryLockout:
        // Device is about to drop BLE to protect a near-empty cell. Carry the
        // lockout flag on the battery state so the UI can show a charging-wait
        // banner instead of treating the disconnect as an error.
        ref
            .read(deviceBatteryLevelProvider(deviceId).notifier)
            .updateBatteryLevel(parser.parseLowBatteryLockout(data));
        break;
      case ResponseCommand.getCo2History:
        final reply = parser.parseGetCo2History(data);
        List<DeviceData> readings(List<HistorySample> samples) => [
              for (final sample in samples)
                DeviceData(
                    deviceId: deviceId,
                    dateTime: sample.at,
                    type: sample.type.index,
                    value: sample.value),
            ];
        final download = deviceHistoryDataRequestProvider(deviceId);
        switch (reply) {
          case HistoryComplete():
            if (bleDevice.deviceModel != DeviceModel.airspotSlim &&
                !AppUtils.isNewFirmwareVersion(bleDevice.firmwareVersion)) {
              ref.read(download.notifier).completeLegacyTransfer();
            } else {
              ref
                  .read(deviceDataDownloadProvider(deviceId).notifier)
                  .setDataDownloadedFromDevice();
            }
          case LegacyHistory(:final samples):
            ref
                .read(download.notifier)
                .receiveLegacyReadings(readings(samples));
          case HistoryPage(:final samples, :final page):
            if (ref.read(download) is! AsyncNone) {
              ref.read(download.notifier).handleHistoricalDataResponse(
                  readings(samples),
                  pageNumber: page);
            }
            if (ref.read(deviceDataDumpProvider(deviceId)) is AsyncInProgress) {
              ref
                  .read(deviceDataDumpProvider(deviceId).notifier)
                  .updateData(bytesToHexStr(data)!);
            }
          case HistoryPointer(:final page):
            if (ref.read(download) is! AsyncNone) {
              ref.read(download.notifier).handleHistoricalDataResponse(page);
            }
          case null:
            if (bleDevice.deviceModel == DeviceModel.airspotSlim &&
                ref.read(download) is! AsyncNone) {
              ref.read(download.notifier).handleHistoricalDataResponse(null);
            }
        }
        break;
      case ResponseCommand.getMemoryDump:
        ref
            .read(deviceDataDumpProvider(deviceId).notifier)
            .addMemoryDump(parser.parseMemoryDump(data));
        break;
      case ResponseCommand.populateFakeData:
        ref
            .read(populateFakeDataProvider(deviceId).notifier)
            .populateFakeDataComplete();
      case ResponseCommand.resetSensorResult:
        final value = parser.parseOneByte(data, 4);
        ref
            .read(deviceSensorResetProvider(deviceId).notifier)
            .setSensorResetDone(value);
        break;
      case ResponseCommand.ascData:
        final value = parser.parseAscData(data);
        ref.read(deviceASCDataProvider(deviceId).notifier).setAscData(value);
        break;
      case ResponseCommand.ascDayCount:
        final value = parser.parseOneByte(data, 4);
        ref.read(deviceAscDayProvider(deviceId).notifier).setNextAscDate(value);
        break;
      case ResponseCommand.getDeviceVariant:
        final value = parser.parseOneByte(data, 4);
        ref
            .read(deviceVariantProvider(deviceId).notifier)
            .setDeviceVariant(DeviceVariant.fromValue(value));
        break;
      case ResponseCommand.getSensorDetails:
        ref
            .read(sensorConfigurationProvider(deviceId).notifier)
            .updateSensorConfigData(parser.parseSensorDetails(data));
        break;
      default:
        break;
    }

    return null;
  }
}
