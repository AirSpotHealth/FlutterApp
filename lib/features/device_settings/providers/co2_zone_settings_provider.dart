import 'package:airspothealth/core/models/device_settings.dart';
import 'package:airspothealth/core/providers/ble_device_communication_provider.dart';
import 'package:airspothealth/core/providers/device_settings_provider.dart';
import 'package:airspothealth/core/utils/device_cmd_utils.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'co2_zone_settings_provider.g.dart';

typedef Co2ZoneState = ({
  DeviceThresholds saved,
  DeviceThresholds draft,
  bool saving,
});

@riverpod
class Co2ZoneSettings extends _$Co2ZoneSettings {
  int _generation = 0;

  @override
  Co2ZoneState build(String deviceId) {
    ref.onDispose(() => _generation++);
    final thresholds =
        deviceSettingsProvider(deviceId).select((s) => s.thresholds);
    ref.listen(thresholds, (_, next) {
      final draft = state.draft;
      final saved = state.saved;
      state = (
        saved: next,
        draft: next.copyWith(
          greenUpperLimit: draft.greenUpperLimit == saved.greenUpperLimit
              ? null
              : draft.greenUpperLimit,
          yellowUpperLimit: draft.yellowUpperLimit == saved.yellowUpperLimit
              ? null
              : draft.yellowUpperLimit,
        ),
        saving: state.saving,
      );
    });
    final initial = ref.read(thresholds);
    return (saved: initial, draft: initial, saving: false);
  }

  void edit({int? greenUpperLimit, int? yellowUpperLimit}) {
    if (state.saving) return;
    final draft = state.draft.copyWith(
        greenUpperLimit: greenUpperLimit, yellowUpperLimit: yellowUpperLimit);
    state = (saved: state.saved, draft: draft, saving: false);
  }

  Future<void> save() async {
    if (state.saving) throw StateError('A zone settings write is in progress');
    final draft = state.draft;
    if (draft == state.saved) return;
    if (draft.greenUpperLimit >= draft.yellowUpperLimit) {
      throw ArgumentError('Green limit must be below the upper limit');
    }
    final generation = _generation;
    final link = ref.keepAlive();
    state = (saved: state.saved, draft: draft, saving: true);
    try {
      final sent = await ref
          .read(bleDeviceCommunicationProvider(deviceId).notifier)
          .sendCommand(DeviceCmdUtils.setGraphThreshold(
              draft.greenUpperLimit, draft.yellowUpperLimit));
      if (generation != _generation || !sent) {
        throw StateError('Bluetooth write did not complete');
      }
      ref
          .read(deviceSettingsProvider(deviceId).notifier)
          .updateSetting((s) => s.copyWith(thresholds: draft));
      state = (saved: draft, draft: draft, saving: true);
    } finally {
      if (generation == _generation) {
        state = (saved: state.saved, draft: state.draft, saving: false);
      }
      link.close();
    }
  }
}
