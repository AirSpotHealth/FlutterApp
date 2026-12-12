import 'package:airspothealth/features/device_settings/widgets/setting_switch_row.dart';
import 'package:airspothealth/features/device_settings/widgets/device_setting_feedback.dart';
import 'package:airspothealth/core/providers/device_settings_provider.dart';
import 'package:airspothealth/core/utils/assets.dart';
import 'package:airspothealth/core/utils/extensions.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class FlightModeWidget extends ConsumerWidget {
  const FlightModeWidget({required this.deviceId, super.key});

  final String deviceId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = deviceSettingsProvider(deviceId);
    final enabled = ref.watch(settings.select((s) => s.flightMode));
    return SettingSwitchRow(
      title: 'Flight Mode',
      asset: Assets.flightMode,
      value: enabled,
      linkLabel: 'Learn more',
      onLinkPressed: () => context
          .tryLaunchUrl('https://airspothealth.com/a/blog/flight-mode-airspot'),
      onChanged: (value) {
        if (!checkSettingConnection(ref, deviceId)) return;
        context.saveDeviceSetting(
            ref.read(settings.notifier).setFlightMode(value));
      },
    );
  }
}
