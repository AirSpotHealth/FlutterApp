import 'package:airspothealth/core/services/device_repository.dart';
import 'package:airspothealth/core/models/device_settings.dart';
import 'package:airspothealth/core/providers/ble_device_communication_provider.dart';
import 'package:airspothealth/core/utils/device_cmd_utils.dart';
import 'package:airspothealth/core/models/device_ui_mode.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'device_settings_provider.g.dart';

@Riverpod(name: 'deviceSettingsProvider', keepAlive: true)
class DeviceSettingsNotifier extends _$DeviceSettingsNotifier {
  @override
  DeviceSettings build(String arg) {
    ref.onDispose(() => _generation++);
    _writing = false;
    final repository = ref.watch(deviceRepositoryProvider(arg));
    final subscription =
        repository.watchSettings().listen((value) => state = value);
    ref.onDispose(subscription.cancel);
    return repository.settings();
  }

  int _generation = 0;
  bool _writing = false;

  void updateSetting(DeviceSettings Function(DeviceSettings) update) {
    state = ref.read(deviceRepositoryProvider(arg)).editSettings(update);
  }

  Future<void> _write(DeviceSettings Function(DeviceSettings) change,
      List<int> Function(DeviceSettings) command,
      {DeviceSettings? basedOn}) async {
    if (_writing) throw const DeviceSettingBusy();
    final generation = _generation;
    final current =
        basedOn ?? ref.read(deviceRepositoryProvider(arg)).settings();
    final next = change(current);
    if (current == next) return;
    _writing = true;
    try {
      final sent = await ref
          .read(bleDeviceCommunicationProvider(arg).notifier)
          .sendCommand(command(next));
      if (!sent || generation != _generation) {
        throw StateError('Bluetooth write did not complete');
      }
      updateSetting(change);
    } finally {
      if (generation == _generation) _writing = false;
    }
  }

  Future<void> setAlarm(bool value) =>
      _write((s) => s.copyWith(alarmEnabled: value), (s) => s.alarmCmd);
  Future<void> setVibration(bool value) =>
      _write((s) => s.copyWith(vibrationEnabled: value), (s) => s.vibrationCmd);
  Future<void> setPowerMode(PowerMode value) =>
      _write((s) => s.copyWith(powerMode: value), (s) => s.powerModeCmd);
  Future<void> setContinuousScreen(bool value) => _write(
      (s) => s.copyWith(continuosScreenEnabled: value),
      (s) => s.continuousScreenCmd);
  Future<void> setAutoSyncTime(bool value) =>
      _write((s) => s.copyWith(autoSyncTime: value), (s) => s.autoSyncTimeCmd);
  Future<void> setAutoCalibration(bool value) => _write(
      (s) => s.copyWith(autoCalibration: value), (s) => s.autoCalibrationCmd);
  Future<void> setCalibrationTarget(int value) => _write(
      (s) => s.copyWith(recalibrationTarget: value),
      (s) => DeviceCmdUtils.setRecalibrationTarget(s.recalibrationTarget));
  Future<void> setScaling(double value) => _write(
      (s) => s.copyWith(scaling: value),
      (s) => DeviceCmdUtils.setScaleFactor(s.scaling));
  Future<void> setFlightMode(bool value) => _write(
      (s) => s.copyWith(flightMode: value),
      (s) => DeviceCmdUtils.setFlightMode(s.flightMode));

  Future<void> setGraph({UIMode? mode, int? min, int? max}) async {
    final current = ref.read(deviceRepositoryProvider(arg)).settings();
    final selectedMode = mode ?? current.uiMode;
    final lower = min ?? current.graphMinValue;
    final upper = max ?? current.graphMaxValue;
    return _write(
        (s) => s.copyWith(
            uiMode: selectedMode, graphMinValue: lower, graphMaxValue: upper),
        (s) => DeviceCmdUtils.setGraphMode(
            s.uiMode.index, s.graphMaxValue, s.graphMinValue),
        basedOn: current);
  }

  Future<void> setDnd({bool? enabled, DateTime? start, DateTime? end}) async {
    final current = ref.read(deviceRepositoryProvider(arg)).settings();
    final active = enabled ?? current.dndEnabled;
    final from = start ??
        current.dndStartTime ??
        (enabled == null ? null : current.defaultDndStartTime);
    final until = end ??
        current.dndEndTime ??
        (enabled == null ? null : current.defaultDndEndTime);
    return _write(
        (s) => s.copyWith(
            dndEnabled: active, dndStartTime: from, dndEndTime: until),
        (s) => s.dndCmd,
        basedOn: current);
  }
}

class DeviceSettingBusy implements Exception {
  const DeviceSettingBusy();
}
