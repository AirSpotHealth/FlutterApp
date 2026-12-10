import 'package:airspothealth/core/providers/device_settings_provider.dart';
import 'package:airspothealth/core/router/route_names.dart';
import 'package:airspothealth/core/utils/assets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:airspothealth/features/device_settings/widgets/device_setting_feedback.dart';
import 'package:airspothealth/features/device_settings/widgets/setting_switch_row.dart';

enum AlarmOutput { sound, vibration }

class AlarmSettingWidget extends ConsumerWidget {
  const AlarmSettingWidget(
      {super.key, required this.deviceId, required this.output});
  final String deviceId;
  final AlarmOutput output;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sound = output == AlarmOutput.sound;
    final settings = deviceSettingsProvider(deviceId);
    final enabled = ref.watch(
        settings.select((s) => sound ? s.alarmEnabled : s.vibrationEnabled));
    return SettingSwitchRow(
      title: sound ? 'Alarm' : 'Vibrate',
      asset: sound ? Assets.alarmSettings : Assets.vibrateSettings,
      value: enabled,
      linkLabel: 'Advanced',
      onLinkPressed: () => context.pushNamed(RouteNames.advancedAlarmSettings,
          pathParameters: {'deviceId': deviceId}),
      onChanged: (value) {
        if (!checkSettingConnection(ref, deviceId)) return;
        final actions = ref.read(settings.notifier);
        context.saveDeviceSetting(
            sound ? actions.setAlarm(value) : actions.setVibration(value));
      },
    );
  }
}
