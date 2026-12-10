import 'package:airspothealth/features/device_settings/widgets/setting_switch_row.dart';
import 'package:airspothealth/core/providers/ble_device_communication_provider.dart';
import 'package:airspothealth/core/providers/device_settings_provider.dart';
import 'package:airspothealth/core/services/live_activity_service.dart';
import 'package:airspothealth/core/utils/assets.dart';
import 'package:airspothealth/core/utils/constants.dart';
import 'package:airspothealth/core/utils/device_cmd_utils.dart';
import 'package:airspothealth/core/utils/extensions.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class LiveActivitySettingWidget extends ConsumerWidget {
  const LiveActivitySettingWidget({required this.deviceId, super.key});

  final String deviceId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = deviceSettingsProvider(deviceId);
    final enabled = ref.watch(settings.select((s) => s.showLiveActivity));
    return SettingSwitchRow(
      title: 'Live Activity',
      asset: Assets.liveActivity,
      value: enabled,
      linkLabel: 'Learn more',
      onLinkPressed: () =>
          context.tryLaunchUrl(Constants.liveActivityLearnMoreUrl),
      onChanged: (value) {
        ref
            .read(settings.notifier)
            .updateSetting((s) => s.copyWith(showLiveActivity: value));
        if (value) {
          ref
              .read(bleDeviceCommunicationProvider(deviceId).notifier)
              .sendCommand(DeviceCmdUtils.getCO2());
        } else {
          LiveActivityService().removeDeviceLiveActivity(deviceId);
        }
      },
    );
  }
}
