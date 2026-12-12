import 'device_setting_feedback.dart';
import 'package:airspothealth/features/device_settings/widgets/setting_switch_row.dart';
import 'package:airspothealth/core/providers/device_settings_provider.dart';
import 'package:airspothealth/core/utils/assets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AutoConnectSettingWidget extends ConsumerWidget {
  const AutoConnectSettingWidget({required this.deviceId, super.key});

  final String deviceId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = deviceSettingsProvider(deviceId);
    final enabled = ref.watch(settings.select((s) => s.autoConnect));
    return SettingSwitchRow(
      title: 'Auto Connect',
      asset: Assets.autoConnectSettings,
      value: enabled,
      onChanged: (value) {
        if (!checkSettingConnection(ref, deviceId)) return;
        ref
            .read(settings.notifier)
            .updateSetting((s) => s.copyWith(autoConnect: value));
      },
    );
  }
}
