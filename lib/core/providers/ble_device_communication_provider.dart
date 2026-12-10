import 'dart:io';

import 'package:airspothealth/core/models/device_model.dart';
import 'package:airspothealth/core/models/device_settings.dart';
import 'package:airspothealth/core/providers/ble_connected_devices_provider.dart';
import 'package:airspothealth/core/providers/ble_saved_devices_provider.dart';
import 'package:airspothealth/core/providers/device_settings_provider.dart';
import 'package:airspothealth/core/services/ble_communicator_service.dart';
import 'package:airspothealth/core/services/ble_data_service.dart';
import 'package:airspothealth/core/services/ble_device_communicator.dart';
import 'package:airspothealth/core/services/data_logger_service.dart';
import 'package:airspothealth/core/services/device_repository.dart';
import 'package:airspothealth/core/services/device_session.dart';
import 'package:airspothealth/core/services/live_activity_service.dart';
import 'package:airspothealth/core/utils/device_cmd_utils.dart';
import 'package:airspothealth/core/utils/extensions.dart';
import 'package:airspothealth/core/utils/local_date_format.dart';
import 'package:airspothealth/features/app_setup/providers/dev_mode_provider.dart';
import 'package:airspothealth/features/device_graph/providers/ble_device_provider.dart';
import 'package:airspothealth/features/device_graph/providers/device_history_data_request_provider.dart';
import 'package:airspothealth/features/device_settings/providers/sensor_configuration_provider.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:material_ui/material_ui.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../services/live_reading_delivery.dart';

part 'ble_device_communication_provider.g.dart';

@Riverpod(name: 'bleDeviceCommunicationProvider', keepAlive: true)
class BleDeviceCommunicationNotifier extends _$BleDeviceCommunicationNotifier {
  late LiveReadingDelivery _delivery;

  late BleDeviceCommunicator _communicator;

  BluetoothDevice? get device => ref
      .read(bleConnectedDevicesProvider)
      .firstWhereOrNull((device) => device.remoteId.str == arg);

  String get deviceId => arg;

  final _session = DeviceSession();

  @override
  int? build(String arg) {
    final repository = ref.watch(deviceRepositoryProvider(arg));
    _delivery = LiveReadingDelivery(
        ref, repository, () => device, (value) => state = value);
    _communicator = BleCommunicatorService.instance.communicator(arg);
    // Set up refresh callbacks based on platform
    if (Platform.isIOS) {
      _setupLiveActivityRefreshCallback();
    } else if (Platform.isAndroid) {
      _setupWidgetRefreshCallback();
    }

    // Set up unified dismissal callback for both platforms
    _setupUnifiedDismissalCallback();

    ref.onDispose(() {
      _session.disconnect();
      _delivery.disconnect();
      // Clear refresh callbacks when this provider is disposed
      LiveActivityService().clearDeviceRefreshCallback(deviceId);
      // Clear dismissal callbacks when this provider is disposed
      LiveActivityService().clearDeviceDismissalCallback(deviceId);
    });
    return repository.latestValue();
  }

  void _setupLiveActivityRefreshCallback() {
    LiveActivityService().setDeviceRefreshCallback(deviceId, () {
      debugPrint('Live Activity refresh triggered for device: $deviceId');
      _handleLiveActivityRefresh();
    });
  }

  void _setupUnifiedDismissalCallback() {
    LiveActivityService().setDeviceDismissalCallback(deviceId,
        (String dismissedDeviceId) {
      debugPrint(
          'Live Activity/Notification dismissed for device: $dismissedDeviceId');
      _handleUnifiedDismissal(dismissedDeviceId);
    });
  }

  void _handleUnifiedDismissal(String dismissedDeviceId) {
    debugPrint(
        'Handling unified dismissal for device: $dismissedDeviceId, disabling setting');

    try {
      // Update the device settings to disable live activity
      final currentSettings =
          ref.read(deviceSettingsProvider(dismissedDeviceId));
      ref
          .read(deviceSettingsProvider(dismissedDeviceId).notifier)
          .updateSettings(
            currentSettings.copyWith(showLiveActivity: false),
            sendCommands: false, // Don't send BLE commands for this setting
          );

      debugPrint(
          'Live Activity setting disabled for device: $dismissedDeviceId');
    } catch (e) {
      debugPrint(
          'Error disabling live activity setting for device $dismissedDeviceId: $e');
    }
  }

  void _handleLiveActivityRefresh() {
    // Request fresh CO2 data from the device
    debugPrint('Requesting fresh CO2 data for Live Activity refresh');

    if (device == null || device!.isConnected == false) {
      debugPrint('Device not connected, cannot refresh CO2 data');
      return;
    }

    // Send CO2 request command to get fresh data
    sendCommand(DeviceCmdUtils.refreshCO2()).then((success) {
      if (success) {
        debugPrint('CO2 refresh command sent successfully');
      } else {
        debugPrint('Failed to send CO2 refresh command');
      }
    });
  }

  void _setupWidgetRefreshCallback() {
    // Use unified LiveActivityService for both widget and notification refresh
    LiveActivityService().setDeviceRefreshCallback(deviceId, () {
      debugPrint('Unified refresh triggered for device: $deviceId');
      _handleWidgetRefresh();
    });
  }

  void _handleWidgetRefresh() {
    // Request fresh CO2 data from the device
    debugPrint('Requesting fresh CO2 data for Widget refresh');

    if (device == null || device!.isConnected == false) {
      debugPrint('Device not connected, cannot refresh CO2 data');
      return;
    }

    // Send CO2 request command to get fresh data
    sendCommand(DeviceCmdUtils.refreshCO2()).then((success) {
      if (success) {
        debugPrint('CO2 refresh command sent successfully');
      } else {
        debugPrint('Failed to send CO2 refresh command');
      }
    });
  }

  Future<void> disconnectSession() async {
    _session.disconnect();
    _communicator.reset();
    await _delivery.disconnect();
  }

  Future<bool> setConnected() {
    if (_communicator.isSuspended) return Future.value(false);
    return _session.connect(_communicator.dataStream, _handleNotificationData,
        (current) async {
      if (!await _communicator.initialize() || !current()) return false;
      _updateDeviceModel();
      await _getInitialData(current);
      if (!current()) return false;
      ref
          .read(deviceHistoryDataRequestProvider(deviceId).notifier)
          .resumeAfterUpdate();
      return true;
    });
  }

  void _updateDeviceModel() {
    final saved = ref.read(bleSavedDevicesProvider.notifier).getDeviceById(arg);
    // Slim is identified from scan-response SMP UUID; without MCUmgr GATT we must
    // not downgrade a known Slim to Screen on reconnect.
    if (saved?.deviceModel == DeviceModel.airspotSlim) {
      return;
    }
    if (_communicator.isSlimDevice) {
      ref
          .read(bleSavedDevicesProvider.notifier)
          .updateDeviceModel(arg, DeviceModel.airspotSlim);
      debugPrint('Device $arg model set to ${DeviceModel.airspotSlim}');
      return;
    }
    if (saved?.deviceModel == null) {
      ref
          .read(bleSavedDevicesProvider.notifier)
          .updateDeviceModel(arg, DeviceModel.airspotScreen);
      debugPrint('Device $arg model set to ${DeviceModel.airspotScreen}');
    }
  }

  void _handleNotificationData(List<int> data) {
    debugPrint(
        'Data received: $deviceId, ${BleDataService.bytesToHexStr(data)}');

    _checkIfLogData(data, DateTime.now());

    final saved = ref.read(bleDeviceProvider(deviceId));
    final reading = BleDataService.parseResponseCommand(ref, saved, data);
    if (reading != null) _delivery.receive(reading, saved);
  }

  Future<void> _getInitialData(bool Function() current) async {
    final DeviceSettings? deviceSettings =
        ref.read(deviceSettingsProvider(deviceId));

    final commands = [
      if (deviceSettings?.autoSyncTime == true) DeviceCmdUtils.setTime(),
      DeviceCmdUtils.getBatteryLevel(),
      DeviceCmdUtils.getCO2(),
      DeviceCmdUtils.getInitialData(),
      DeviceCmdUtils.getFirmVersion(),
      DeviceCmdUtils.getAlias(),
    ];

    for (final command in commands) {
      if (!current()) return;
      await sendCommand(command);
    }

    if (!current()) return;
    // Refresh on reconnect: an OTA may replace a legacy placeholder identity.
    if (ref.read(sensorConfigurationProvider(deviceId).exists)) {
      await ref.read(sensorConfigurationProvider(deviceId).notifier).refresh();
    } else {
      ref.read(sensorConfigurationProvider(deviceId));
    }
  }

  Future<bool> sendCommand(List<int> data) async {
    if (_communicator.isSuspended) return false;
    if (device == null || device!.isConnected == false) {
      debugPrint('Device not found or not connected');
      return false;
    }

    final bool success = await _communicator.sendCommand(data);
    final DateTime dateTime = DateTime.now();

    if (success) {
      debugPrint(
          'Current date time: ${LocalDateFormat.instance.systemDateFormat.format(dateTime)} ${LocalDateFormat.instance.systemTimeFormat.format(dateTime)}');
      _checkIfLogData(data, dateTime, sent: true, st: true);
    } else {
      DataLoggerService().logData(
        deviceId: device?.advName ?? deviceId,
        value: BleDataService.bytesToHexStr(data),
        dateTime: dateTime,
        sent: true,
      );
    }
    return success;
  }

  void _checkIfLogData(dynamic value, DateTime dateTime,
      {bool sent = false, bool st = false}) {
    final bool? devMode = ref.read(devModeProvider);

    if (devMode == true) {
      DataLoggerService().logData(
        deviceId: deviceId,
        value: BleDataService.bytesToHexStr(value),
        dateTime: dateTime,
        sent: sent,
        st: st,
      );
    }
  }
}
