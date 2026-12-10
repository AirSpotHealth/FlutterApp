import 'package:isar_plus/isar_plus.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../features/device_settings/widgets/device_ui_mode_widget.dart';
import '../models/ble_device.dart';
import '../models/device_data.dart';
import '../models/device_data_type.dart';
import '../models/device_settings.dart';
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

  void updateDevice(BleDevice Function(BleDevice) change) {
    storage.write((isar) {
      final saved = isar.bleDevices.get(deviceId);
      if (saved != null) isar.bleDevices.put(change(saved));
    });
  }

  BleDevice? savedDevice() =>
      storage.read((isar) => isar.bleDevices.get(deviceId));

  BleDevice? recordFetchedRange(DateTime start, DateTime end) {
    BleDevice? updated;
    updateDevice((saved) {
      final previousStart = saved.lastFetchedStartDate;
      final previousEnd = saved.lastFetchedEndDate;
      // Screen stores one continuous span. Disjoint downloads cannot certify
      // the gap between them.
      const second = Duration(seconds: 1);
      final joins = previousStart != null &&
          previousEnd != null &&
          !start.isAfter(previousEnd.add(second)) &&
          !end.isBefore(previousStart.subtract(second));
      return updated = saved.copyWith(
        lastFetchedStartDate:
            joins && previousStart.isBefore(start) ? previousStart : start,
        lastFetchedEndDate:
            joins && previousEnd.isAfter(end) ? previousEnd : end,
      );
    });
    return updated;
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

  IsarQuery<DeviceData> historyQuery(DateTime start, DateTime end) =>
      storage.deviceDatas
          .where()
          .deviceIdEqualTo(deviceId)
          .dateTimeBetween(start, end)
          .typeEqualTo(DeviceDataType.co2.index)
          .valueGreaterThan(0)
          .sortByDateTime()
          .build();

  void clearHistory() {
    storage.write((isar) {
      isar.deviceDatas.where().deviceIdEqualTo(deviceId).deleteAll();
      HistoryCoverageService.clearDevice(isar, deviceId);
    });
    invalidateWindow();
  }

  void saveHistory(List<DeviceData> readings) {
    storage.write((isar) => isar.deviceDatas.putAll(readings));
    invalidateWindow();
  }
}
