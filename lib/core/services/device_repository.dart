import 'package:airspothealth/core/models/zone_percentages.dart';
import 'package:isar_plus/isar_plus.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:airspothealth/core/models/device_ui_mode.dart';
import '../models/ble_device.dart';
import '../models/device_data.dart';
import '../models/device_data_type.dart';
import '../models/device_settings.dart';
import '../models/notification_preferences.dart';
import '../protocol/initial_settings_reply.dart';
import '../providers/isar_service_provider.dart';
import 'history_coverage_service.dart';
import 'isar_service.dart';

part 'device_repository.g.dart';

@riverpod
DeviceRepository deviceRepository(Ref ref, String deviceId) =>
    DeviceRepository(ref.watch(isarServiceProvider), deviceId);

class DeviceRepository {
  DeviceRepository(this.storage, this.deviceId);
  final IsarService storage;
  final String deviceId;

  BleDevice? updateDevice(BleDevice Function(BleDevice) change) {
    BleDevice? updated;
    storage.write((isar) {
      final saved = isar.bleDevices.get(deviceId);
      if (saved == null) return;
      final next = change(saved);
      isar.bleDevices.put(next);
      updated = next;
    });
    return updated;
  }

  void saveDevice(BleDevice device) =>
      storage.write((isar) => isar.bleDevices.put(device));

  DeviceSettings settings() => storage.read((isar) =>
      isar.deviceSettings.get(deviceId) ??
      DeviceSettings.empty(deviceId: deviceId));

  Stream<DeviceSettings> watchSettings() => storage.deviceSettings
      .where()
      .deviceIdEqualTo(deviceId)
      .watch(fireImmediately: true)
      .map((rows) =>
          rows.firstOrNull ?? DeviceSettings.empty(deviceId: deviceId));

  void saveSettings(DeviceSettings value) =>
      storage.write((isar) => isar.deviceSettings.put(value));

  DeviceSettings editSettings(DeviceSettings Function(DeviceSettings) change) {
    late DeviceSettings next;
    storage.write((isar) {
      final current = isar.deviceSettings.get(deviceId) ??
          DeviceSettings.empty(deviceId: deviceId);
      next = change(current);
      isar.deviceSettings.put(next);
    });
    return next;
  }

  NotificationPreferences preferences() => storage.read((isar) =>
      isar.notificationPreferences.get(deviceId)?.forCurrentApp() ??
      NotificationPreferences.empty(deviceId: deviceId));

  void savePreferences(NotificationPreferences value) =>
      storage.write((isar) => isar.notificationPreferences.put(value));

  DeviceData? latestOfType(DeviceDataType type) =>
      storage.read((isar) => isar.deviceDatas
          .where()
          .deviceIdEqualTo(deviceId)
          .typeEqualTo(type.index)
          .sortByDateTimeDesc()
          .findFirst());

  BleDevice? savedDevice() =>
      storage.read((isar) => isar.bleDevices.get(deviceId));

  BleDevice? recordFetchedRange(DateTime start, DateTime end) {
    return updateDevice((saved) {
      final previousStart = saved.lastFetchedStartDate;
      final previousEnd = saved.lastFetchedEndDate;
      // Screen stores one continuous span. Disjoint downloads cannot certify
      // the gap between them.
      const second = Duration(seconds: 1);
      final joins = previousStart != null &&
          previousEnd != null &&
          !start.isAfter(previousEnd.add(second)) &&
          !end.isBefore(previousStart.subtract(second));
      return saved.copyWith(
        lastFetchedStartDate:
            joins && previousStart.isBefore(start) ? previousStart : start,
        lastFetchedEndDate:
            joins && previousEnd.isAfter(end) ? previousEnd : end,
      );
    });
  }

  void applySettings(InitialSettingsReply reply) {
    storage.write((isar) {
      final settings = isar.deviceSettings.get(deviceId) ??
          DeviceSettings.empty(deviceId: deviceId);
      final alarms = reply.alarms;
      isar.deviceSettings.put(settings.copyWith(
        alarmEnabled: reply.alarm,
        vibrationEnabled: reply.vibration,
        powerMode: PowerMode.fromValue(reply.powerMode),
        thresholds: DeviceThresholds(
            greenUpperLimit: reply.greenLimit,
            yellowUpperLimit: reply.yellowLimit),
        continuosScreenEnabled: reply.continuousScreen,
        autoCalibration: reply.autoCalibration,
        dndEnabled: reply.dnd,
        dndStartTime: reply.dndStart,
        dndEndTime: reply.dndEnd,
        recalibrationTarget: reply.calibrationTarget,
        uiMode: UIMode.fromValue(reply.uiMode),
        graphMaxValue: reply.graphMax,
        graphMinValue: reply.graphMin,
        screenOnAlarm: reply.screenOnAlarm,
        alarmOnCo2Fall: reply.alarmOnFall,
        alarmLevels: alarms == null
            ? defaultAlarmLevels
            : [
                for (var i = 0; i < alarms.length; i++)
                  AlarmLevel(
                      id: i,
                      co2Threshold: alarms[i].threshold,
                      repeatCount: alarms[i].repeat,
                      enabled: alarms[i].enabled),
              ],
        scaling: reply.scaling,
        flightMode: reply.flightMode,
      ));
    });
  }

  List<DeviceData>? _recent;

  void invalidateWindow() => _recent = null;

  List<DeviceData> get _window =>
      _recent ??= storage.read<List<DeviceData>>((isar) => isar.deviceDatas
          .where()
          .deviceIdEqualTo(deviceId)
          .typeEqualTo(DeviceDataType.co2.index)
          .sortByDateTimeDesc()
          .findAll(limit: 40)
          .toList());

  int? latestValue() => _window.firstOrNull?.value;

  void save(DeviceData reading) {
    storage.write((isar) => isar.deviceDatas.put(reading));
    final cached = _recent;
    if (cached == null || reading.type != DeviceDataType.co2.index) return;
    cached.removeWhere((entry) => entry.id == reading.id);
    final index =
        cached.indexWhere((entry) => !entry.dateTime.isAfter(reading.dateTime));
    cached.insert(index < 0 ? cached.length : index, reading);
    if (cached.length > 40) cached.removeLast();
  }

  List<int> windowEndingWith(DeviceData reading) {
    final previous = _window
        .where((entry) => entry.id != reading.id)
        .take(39)
        .map((entry) => entry.value)
        .toList();
    return [...previous.reversed, reading.value];
  }

  Future<ZonePercentages> widgetZones(
      DateTime day, DeviceThresholds thresholds) {
    final id = deviceId;
    final start = DateTime(day.year, day.month, day.day);
    final end = DateTime(day.year, day.month, day.day + 1);
    return storage.readAsync((isar) {
      final readings = isar.deviceDatas
          .where()
          .deviceIdEqualTo(id)
          .typeEqualTo(DeviceDataType.co2.index)
          .dateTimeGreaterThanOrEqualTo(start)
          .dateTimeLessThan(end)
          .valueProperty()
          .findAll();
      final counts = ZoneCounts();
      // The native widget includes each upper limit in the lower zone.
      for (final value in readings) {
        counts.add(value,
            firstAmber: thresholds.greenUpperLimit + 1,
            firstRed: thresholds.yellowUpperLimit + 1);
      }
      return counts.summary();
    });
  }

  IsarQuery<DeviceData> historyQuery(DateTime start, DateTime end) =>
      storage.deviceDatas
          .where()
          .deviceIdEqualTo(deviceId)
          .dateTimeBetween(start, end)
          .typeEqualTo(DeviceDataType.co2.index)
          .valueGreaterThan(0)
          .sortByDateTime()
          .build();

  void resetHistory({required bool clearReadings, bool clearSettings = false}) {
    storage.write((isar) {
      final saved = isar.bleDevices.get(deviceId);
      if (saved != null) {
        isar.bleDevices.put(saved.copyWith(clearFetchDates: true));
      }
      if (clearSettings) isar.deviceSettings.delete(deviceId);
      if (clearReadings) {
        isar.deviceDatas.where().deviceIdEqualTo(deviceId).deleteAll();
      }
      HistoryCoverageService.clearDevice(isar, deviceId);
    });
    if (clearReadings) invalidateWindow();
  }

  List<DeviceData> exportReadings(DateTime start, DateTime end) {
    final rows = storage.read((isar) => isar.deviceDatas
        .where()
        .deviceIdEqualTo(deviceId)
        .not()
        .typeEqualTo(DeviceDataType.empty.index)
        .isLiveCo2EqualTo(false)
        .dateTimeBetween(start, end)
        .findAll());
    rows.removeWhere(
        (row) => row.value == 0 && row.type == DeviceDataType.co2.index);
    rows.sort((a, b) {
      final time = a.dateTime.compareTo(b.dateTime);
      if (time != 0) return time;
      return deviceDataOrder
          .indexOf(DeviceDataType.values[a.type])
          .compareTo(deviceDataOrder.indexOf(DeviceDataType.values[b.type]));
    });
    return rows;
  }

  void saveHistory(List<DeviceData> readings) {
    storage.write((isar) => isar.deviceDatas.putAll(readings));
    invalidateWindow();
  }
}
