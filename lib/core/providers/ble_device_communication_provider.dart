import 'package:airspothealth/core/providers/isar_service_provider.dart';
import 'package:airspothealth/core/services/device_readings_repository.dart';
import 'package:airspothealth/core/services/reading_widget_service.dart';
import 'package:airspothealth/core/services/device_session.dart';
import 'package:airspothealth/core/providers/auto_sync_preference_provider.dart';
import 'dart:async';
import 'dart:io';

import 'package:airspothealth/features/device_graph/providers/device_history_data_request_provider.dart';
import 'package:airspothealth/core/models/ble_device.dart';
import 'package:airspothealth/core/models/device_data.dart';
import 'package:airspothealth/core/models/device_model.dart';
import 'package:airspothealth/core/models/device_data_type.dart';
import 'package:airspothealth/core/models/device_settings.dart';
import 'package:airspothealth/core/providers/auto_sync_provider.dart';
import 'package:airspothealth/core/providers/ble_connected_devices_provider.dart';
import 'package:airspothealth/core/providers/device_settings_provider.dart';
import 'package:airspothealth/core/services/ble_communicator_service.dart';
import 'package:airspothealth/core/services/ble_data_service.dart';
import 'package:airspothealth/core/services/ble_device_communicator.dart';
import 'package:airspothealth/core/services/data_logger_service.dart';
import 'package:airspothealth/core/services/live_activity_service.dart';
import 'package:airspothealth/core/services/sync_service.dart';
import 'package:airspothealth/core/services/ventilation_notification_coordinator.dart';
import 'package:airspothealth/core/utils/device_cmd_utils.dart';
import 'package:airspothealth/core/utils/extensions.dart';
import 'package:airspothealth/core/utils/local_date_format.dart';
import 'package:airspothealth/core/providers/ble_saved_devices_provider.dart';
import 'package:airspothealth/features/app_setup/providers/dev_mode_provider.dart';
import 'package:airspothealth/features/device_graph/providers/ble_device_provider.dart';
import 'package:airspothealth/features/device_settings/models/device_sensor_config_data.dart';
import 'package:airspothealth/features/device_settings/models/progress_model.dart';
import 'package:airspothealth/features/device_settings/providers/sensor_configuration_provider.dart';
import 'package:airspothealth/features/device_settings/providers/sensor_error_provider.dart';
import 'package:airspothealth/features/devices/providers/device_battery_level_provider.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'ble_device_communication_provider.g.dart';

@Riverpod(name: 'bleDeviceCommunicationProvider', keepAlive: true)
class BleDeviceCommunicationNotifier extends _$BleDeviceCommunicationNotifier {
  late DeviceReadingsRepository _readings;
  final _activityUpdates = DeviceSurfaceUpdates();
  final _widgetUpdates = DeviceSurfaceUpdates();

  late BleDeviceCommunicator _communicator;

  BluetoothDevice? get device => ref
      .read(bleConnectedDevicesProvider)
      .firstWhereOrNull((device) => device.remoteId.str == arg);

  String get deviceId => arg;

  final _session = DeviceSession();

  @override
  int? build(String arg) {
    _readings = DeviceReadingsRepository(ref.read(isarServiceProvider), arg);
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
      _activityUpdates.cancelPending();
      _widgetUpdates.cancelPending();
      // Clear refresh callbacks when this provider is disposed
      LiveActivityService().clearDeviceRefreshCallback(deviceId);
      // Clear dismissal callbacks when this provider is disposed
      LiveActivityService().clearDeviceDismissalCallback(deviceId);
    });
    return _readings.latestValue();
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
    await Future.wait(
        [_activityUpdates.cancelPending(), _widgetUpdates.cancelPending()]);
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

    final BleDevice device = ref.read(bleDeviceProvider(deviceId));
    final dynamic co2Data =
        BleDataService.parseResponseCommand(ref, device, data);

    if (co2Data is DeviceData) {
      // Check if this is a sensor error (CO2 = 0xFFFF)
      if (co2Data.type == DeviceDataType.sensorError.index) {
        debugPrint('Sensor error detected for device: $deviceId');

        // Extract error info from the original data if available (11-byte format)
        int errorCode = co2Data.value;
        int recoveryAttempts = 0;

        // If we have the full 11-byte response, extract recovery attempts from byte 5
        if (data.length >= 11) {
          recoveryAttempts = data[5];
        }

        // Update sensor error provider
        ref.read(sensorErrorProvider(deviceId).notifier).setError(
              errorCode: errorCode,
              recoveryAttempts: recoveryAttempts,
            );

        // Set state to null to indicate error (UI will show "----")
        state = null;

        // Store error in database for diagnostics
        if (co2Data.isLiveCo2) {
          _readings.save(co2Data);
        }
        return;
      }

      // Normal CO2 reading - clear any previous error
      ref.read(sensorErrorProvider(deviceId).notifier).clearError();

      state = co2Data.value == 0 ? null : co2Data.value;

      // Store data in database FIRST (before calculating zone analysis)
      if (co2Data.isLiveCo2) {
        _readings.save(co2Data);
        // Note: Zone cache will be invalidated automatically when data count changes

        // Trigger auto-sync to cloud (debounced, non-blocking)
        _triggerAutoSync();

        // Trigger real-time upload for this specific reading (immediate)
        _triggerRealtimeUpload(co2Data);
      }

      // Update home widget with new CO2 value (after data is stored)
      _publishReading(co2Data);
    }
  }

  void _publishReading(DeviceData reading) {
    final deviceId = reading.deviceId;
    final saved = ref.read(bleDeviceProvider(deviceId));
    final advertisedName = device?.advName ?? '';
    final name = saved.alias?.isNotEmpty == true
        ? saved.alias!
        : advertisedName.isNotEmpty
            ? advertisedName
            : saved.name.isNotEmpty
                ? saved.name
                : 'AirSpot Device';
    final at = DateTime.now();

    // Every reading is evaluated, independent of platform delivery latency.
    unawaited(ref
        .read(ventilationCoordinatorProvider)
        .onReading(
          deviceId: deviceId,
          deviceName: name,
          value: reading.value,
          at: at,
        )
        .catchError((Object error) =>
            debugPrint('Ventilation reading failed: $error')));

    final settings = ref.read(deviceSettingsProvider(deviceId));
    final battery = ref.read(deviceBatteryLevelProvider(deviceId));
    final level = battery.level?.toString() ?? '0';
    final interval = saved.deviceModel == DeviceModel.airspotSlim
        ? '10 sec'
        : settings.powerMode.name;
    final connected = device?.isConnected ?? false;
    final history = _readings.windowEndingWith(reading);
    _activityUpdates.enqueue(() => LiveActivityService().updateWithCO2Data(
          deviceId: deviceId,
          co2Value: reading.value.toString(),
          deviceName: name,
          deviceSettings: settings,
          readingInterval: interval,
          batteryLevel: level,
          isCharging: battery.isCharging,
          isConnected: connected,
          co2History: history,
        ));
    _widgetUpdates.enqueue(() => ReadingWidgetService().updateWidget(
          deviceId: deviceId,
          deviceName: name,
          co2Value: reading.value,
          deviceSettings: settings,
          readingInterval: interval,
          batteryLevel: level,
          isCharging: battery.isCharging,
          isConnected: connected,
          co2History: history,
        ));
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

  /// Triggers auto-sync to the cloud after new data is saved locally.
  /// Reads the serial number from sensor config and name/alias from BleDevice.
  void _triggerAutoSync() {
    try {
      // Get serial number from sensor configuration (hardware serial)
      final sensorConfigState = ref.read(sensorConfigurationProvider(deviceId));
      String? serialNumber;
      if (sensorConfigState is AsyncSuccess<DeviceSensorConfigData?>) {
        serialNumber =
            (sensorConfigState.data as DeviceSensorConfigData?)?.serialNumber;
      }

      if (serialNumber == null || serialNumber.isEmpty) {
        debugPrint(
            'AutoSync: No serial number available for $deviceId, skipping');
        return;
      }

      final bleDevice =
          ref.read(bleSavedDevicesProvider.notifier).getDeviceById(deviceId);

      ref.read(autoSyncProvider.notifier).triggerSync(
            bleDeviceId: deviceId,
            serialNumber: serialNumber,
            deviceName: bleDevice?.name ?? device?.advName,
            deviceAlias: bleDevice?.alias,
          );
    } catch (e) {
      debugPrint('AutoSync: Error triggering sync for $deviceId: $e');
    }
  }

  /// Triggers immediate upload of a single reading for real-time dashboard updates.
  void _triggerRealtimeUpload(DeviceData co2Data) {
    if (!ref.read(devModeProvider) || !ref.read(autoSyncPreferenceProvider)) {
      return;
    }
    try {
      // Get serial number from sensor configuration (hardware serial)
      final sensorConfigState = ref.read(sensorConfigurationProvider(deviceId));
      String? serialNumber;
      if (sensorConfigState is AsyncSuccess<DeviceSensorConfigData?>) {
        serialNumber =
            (sensorConfigState.data as DeviceSensorConfigData?)?.serialNumber;
      }

      if (serialNumber == null || serialNumber.isEmpty) return;

      // Use the singleton instance directly
      SyncService()
          .uploadImmediateReading(co2Data, targetDeviceId: serialNumber);
    } catch (e) {
      debugPrint('Realtime Upload Error: $e');
    }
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
