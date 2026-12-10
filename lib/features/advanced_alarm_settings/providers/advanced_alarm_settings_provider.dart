import 'package:airspothealth/core/models/device_settings.dart';
import 'package:airspothealth/core/providers/ble_device_communication_provider.dart';
import 'package:airspothealth/core/providers/device_settings_provider.dart';
import 'package:airspothealth/core/utils/device_cmd_utils.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'advanced_alarm_settings_provider.g.dart';

class AdvancedAlarmSettingsState {
  AdvancedAlarmSettingsState._(this.saved, this.levels, this.busy);

  factory AdvancedAlarmSettingsState.fromSaved(List<AlarmLevel> levels,
      {bool busy = false}) {
    final saved = List<AlarmLevel>.unmodifiable(levels);
    return AdvancedAlarmSettingsState._(saved, saved, busy);
  }

  final List<AlarmLevel> saved;
  final List<AlarmLevel> levels;
  final bool busy;

  bool get hasEdits => !listEquals(saved, levels);

  AdvancedAlarmSettingsState withBusy(bool value) =>
      AdvancedAlarmSettingsState._(saved, levels, value);

  AdvancedAlarmSettingsState edit(int index, AlarmLevel level) {
    if (level == levels[index]) return this;
    final next = levels.toList()..[index] = level;
    return AdvancedAlarmSettingsState._(saved, List.unmodifiable(next), busy);
  }

  // A reconnect can refresh a row while the user is editing another field
  // on that same row. Keep only the field changes the user actually made.
  AdvancedAlarmSettingsState refresh(List<AlarmLevel> incoming) {
    if (listEquals(saved, incoming)) return this;
    final next = incoming.toList();
    for (var i = 0; i < next.length && i < levels.length; i++) {
      final draft = levels[i];
      final before = saved[i];
      if (draft == before) continue;
      next[i] = next[i].copyWith(
        co2Threshold: draft.co2Threshold != before.co2Threshold
            ? draft.co2Threshold
            : null,
        repeatCount:
            draft.repeatCount != before.repeatCount ? draft.repeatCount : null,
        enabled: draft.enabled != before.enabled ? draft.enabled : null,
      );
    }
    return AdvancedAlarmSettingsState._(
        List.unmodifiable(incoming), List.unmodifiable(next), busy);
  }
}

@Riverpod(name: 'advancedAlarmSettingsProvider')
class AdvancedAlarmSettingsNotifier extends _$AdvancedAlarmSettingsNotifier {
  int _generation = 0;

  @override
  AdvancedAlarmSettingsState build(String deviceId) {
    // Invalidation runs onDispose before Riverpod rebuilds the provider.
    ref.onDispose(() => _generation++);
    final levels = deviceSettingsProvider(deviceId)
        .select((settings) => settings.alarmLevels);
    ref.listen(levels, (_, next) => state = state.refresh(next));
    return AdvancedAlarmSettingsState.fromSaved(ref.read(levels));
  }

  void editLevel(int index,
      {int? co2Threshold, int? repeatCount, bool? enabled}) {
    if (index < 0 || index >= state.levels.length || state.busy) return;
    state = state.edit(
        index,
        state.levels[index].copyWith(
            co2Threshold: co2Threshold,
            repeatCount: repeatCount,
            enabled: enabled));
  }

  Future<void> setScreenOnAlarm(bool enabled) => _runWrite(() async {
        if (ref.read(deviceSettingsProvider(deviceId)).screenOnAlarm ==
            enabled) {
          return;
        }
        await _writeSetting(DeviceCmdUtils.setScreenOnAlarm(enabled),
            (settings) => settings.copyWith(screenOnAlarm: enabled));
      });

  Future<void> setAlarmOnCo2Fall(bool enabled) => _runWrite(() async {
        if (ref.read(deviceSettingsProvider(deviceId)).alarmOnCo2Fall ==
            enabled) {
          return;
        }
        await _writeSetting(DeviceCmdUtils.setAlarmOnCo2Fall(enabled),
            (settings) => settings.copyWith(alarmOnCo2Fall: enabled));
      });

  Future<void> saveLevels() => _runWrite(() async {
        final generation = _generation;
        for (var index = 0;
            generation == _generation && index < state.levels.length;
            index++) {
          final level = state.levels[index];
          if (level == state.saved[index]) continue;
          await _writeSetting(
              DeviceCmdUtils.setAdvancedAlarmLevels(index,
                  co2Threshold: level.co2Threshold,
                  repeatCount: level.repeatCount,
                  enabled: level.enabled), (settings) {
            final levels = settings.alarmLevels.toList()..[index] = level;
            return settings.copyWith(alarmLevels: levels);
          });
        }
      });

  Future<void> resetToDefaults() => _runWrite(() async {
        await _writeSetting(
            DeviceCmdUtils.resetAdvancedAlarmsToDefault(),
            (settings) => settings.copyWith(
                alarmLevels: defaultAlarmLevels,
                screenOnAlarm: true,
                alarmOnCo2Fall: false),
            discardEdits: true);
      });

  Future<void> _writeSetting(
      List<int> command, DeviceSettings Function(DeviceSettings) change,
      {bool discardEdits = false}) async {
    final generation = _generation;
    final sent = await ref
        .read(bleDeviceCommunicationProvider(deviceId).notifier)
        .sendCommand(command);
    if (generation != _generation || !sent) {
      throw StateError('Bluetooth write did not complete');
    }
    final settings = deviceSettingsProvider(deviceId);
    ref.read(settings.notifier).updateSetting(change);
    final saved = ref.read(settings).alarmLevels;
    state = discardEdits
        ? AdvancedAlarmSettingsState.fromSaved(saved, busy: true)
        : state.refresh(saved);
  }

  Future<void> _runWrite(Future<void> Function() write) async {
    if (state.busy) throw StateError('An alarm settings write is in progress');
    final generation = _generation;
    final link = ref.keepAlive();
    state = state.withBusy(true);
    try {
      await write();
      if (_generation != generation) {
        throw StateError('Alarm settings editor was closed');
      }
    } finally {
      if (generation == _generation) state = state.withBusy(false);
      link.close();
    }
  }
}
