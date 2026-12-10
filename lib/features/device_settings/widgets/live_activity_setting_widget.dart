import 'package:airspothealth/core/providers/ble_device_communication_provider.dart';
import 'package:airspothealth/core/providers/device_settings_provider.dart';
import 'package:airspothealth/core/services/live_activity_service.dart';
import 'package:airspothealth/core/utils/assets.dart';
import 'package:airspothealth/core/utils/constants.dart';
import 'package:airspothealth/core/utils/device_cmd_utils.dart';
import 'package:airspothealth/core/utils/extensions.dart';
import 'package:airspothealth/features/device_settings/models/setting_item.dart';
import 'package:airspothealth/features/device_settings/widgets/setting_item_widget.dart';
import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class LiveActivitySettingWidget extends ConsumerWidget {
  const LiveActivitySettingWidget({required this.deviceId, super.key});

  final String deviceId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final deviceSettings = ref.watch(deviceSettingsProvider(deviceId));

    return SettingItemWidget(
      onTap: () {},
      item: SettingItem(
        title: 'Live Activity',
        assetIcon: Assets.liveActivity,
        suffixWidget: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            RichText(
              text: TextSpan(
                recognizer: TapGestureRecognizer()
                  ..onTap = () {
                    context.tryLaunchUrl(
                      Constants.liveActivityLearnMoreUrl,
                    );
                  },
                text: 'Learn more',
                style: TextStyle(
                  color: context.textTheme.bodyMedium?.color,
                  fontSize: 12,
                  decoration: TextDecoration.underline,
                ),
              ),
            ),
            const SizedBox(width: 12),
            SizedBox(
              height: 24,
              child: Switch(
                value: deviceSettings.showLiveActivity,
                onChanged: (value) {
                  ref
                      .read(deviceSettingsProvider(deviceId).notifier)
                      .updateSettings(
                        deviceSettings.copyWith(
                            showLiveActivity: !deviceSettings.showLiveActivity),
                      );

                  if (value) {
                    // User toggled ON - start the live activity/notification
                    // Trigger a fresh data update which will start the live activity
                    ref
                        .read(bleDeviceCommunicationProvider(deviceId).notifier)
                        .sendCommand(DeviceCmdUtils
                            .getCO2()); // Get CO2 command to trigger live activity update
                  } else {
                    // User toggled OFF - remove only this device's live activity/notification
                    LiveActivityService().removeDeviceLiveActivity(deviceId);
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
