import 'dart:async';

import 'package:airspothealth/core/models/device_data.dart';
import 'package:airspothealth/core/models/device_data_type.dart';
import 'package:airspothealth/core/providers/auto_sync_preference_provider.dart';
import 'package:airspothealth/core/providers/auto_sync_provider.dart';
import 'package:airspothealth/core/services/reading_widget_service.dart';
import 'package:airspothealth/core/services/sync_service.dart';
import 'package:airspothealth/core/services/ventilation_notification_coordinator.dart';
import 'package:airspothealth/features/device_settings/models/device_sensor_config_data.dart';
import 'package:airspothealth/features/device_settings/models/progress_model.dart';
import 'package:airspothealth/features/device_settings/providers/sensor_configuration_provider.dart';
import 'package:airspothealth/features/device_settings/providers/sensor_error_provider.dart';
import 'package:airspothealth/features/devices/providers/device_battery_level_provider.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/app_setup/providers/dev_mode_provider.dart';
import '../models/ble_device.dart';
import '../models/device_model.dart';
import '../protocol/live_reading.dart';
import '../providers/device_settings_provider.dart';
import 'device_repository.dart';
import 'device_session.dart';
import 'live_activity_service.dart';

class LiveReadingDelivery {
  LiveReadingDelivery(
      this.ref, this.repository, this.device, this.publishValue);
  final Ref ref;
  final DeviceRepository repository;
  final BluetoothDevice? Function() device;
  final void Function(int?) publishValue;
  final _activityUpdates = DeviceSurfaceUpdates();
  final _widgetUpdates = DeviceSurfaceUpdates();

  Future<void> disconnect() async {
    repository.invalidateWindow();
    await Future.wait(
        [_activityUpdates.cancelPending(), _widgetUpdates.cancelPending()]);
  }

  void receive(LiveReading event, BleDevice saved) {
    final deviceId = saved.deviceId;
    final fault = ref.read(sensorErrorProvider(deviceId).notifier);
    switch (event) {
      case SensorFault():
        repository.save(DeviceData(
            deviceId: deviceId,
            dateTime: event.at,
            value: event.code,
            type: DeviceDataType.sensorError.index,
            isLiveCo2: true));
        fault.setError(
            errorCode: event.code, recoveryAttempts: event.recoveryAttempts);
        publishValue(null);
      case Co2Sample():
        final reading = DeviceData(
            deviceId: deviceId,
            dateTime: event.at,
            value: event.ppm,
            temperature: event.temperature,
            humidity: event.humidity,
            isLiveCo2: true);
        repository.save(reading);
        fault.clearError();
        publishValue(event.ppm == 0 ? null : event.ppm);
        _sync(reading, saved);
        _publishReading(reading, saved);
    }
  }

  void _sync(DeviceData reading, BleDevice saved) {
    try {
      final config = ref.read(sensorConfigurationProvider(saved.deviceId));
      if (config is! AsyncSuccess<DeviceSensorConfigData?>) return;
      final serial = (config.data as DeviceSensorConfigData?)?.serialNumber;
      if (serial == null || serial.isEmpty) return;
      ref.read(autoSyncProvider.notifier).triggerSync(
          bleDeviceId: saved.deviceId,
          serialNumber: serial,
          deviceName: saved.name,
          deviceAlias: saved.alias);
      if (ref.read(devModeProvider) && ref.read(autoSyncPreferenceProvider)) {
        unawaited(SyncService()
            .uploadImmediateReading(reading, targetDeviceId: serial));
      }
    } catch (error) {
      debugPrint('Live reading sync failed: $error');
    }
  }

  void _publishReading(DeviceData reading, BleDevice saved) {
    final deviceId = reading.deviceId;
    final advertisedName = device()?.advName ?? '';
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
    final connected = device()?.isConnected ?? false;
    final history = repository.windowEndingWith(reading);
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
}
