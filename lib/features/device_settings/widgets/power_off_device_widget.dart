import 'package:airspothealth/core/models/device_model.dart';
import 'package:airspothealth/core/router/route_names.dart';
import 'package:go_router/go_router.dart';
import 'package:airspothealth/core/providers/ble_saved_devices_provider.dart';
import 'package:airspothealth/core/providers/ble_device_communication_provider.dart';
import 'package:airspothealth/core/theme/app_colors.dart';
import 'package:airspothealth/core/utils/assets.dart';
import 'package:airspothealth/core/utils/device_cmd_utils.dart';
import 'package:airspothealth/core/utils/extensions.dart';
import 'package:airspothealth/core/widgets/app_bottomsheet.dart';
import 'package:airspothealth/core/widgets/button.dart';
import 'package:airspothealth/features/device_settings/models/setting_item.dart';
import 'package:airspothealth/features/device_settings/widgets/setting_item_widget.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class PowerOffDeviceWidget extends ConsumerWidget {
  const PowerOffDeviceWidget({required this.deviceId, super.key});

  final String deviceId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SettingItemWidget(
      item: SettingItem(
        title: 'Power Off Device',
        assetIcon: Assets.powerOff,
        suffixWidget: const SizedBox(),
      ),
      onTap: () => _showPowerOffSheet(ref),
    );
  }

  void _showPowerOffSheet(WidgetRef ref) {
    final isSlim = ref
            .read(bleSavedDevicesProvider.notifier)
            .getDeviceById(deviceId)
            ?.deviceModel ==
        DeviceModel.airspotSlim;
    showModalBottomSheet(
      context: ref.context,
      builder: (context) => AppBottomSheet(
        child: Padding(
          padding: EdgeInsets.only(left: 16, right: 16, top: 2, bottom: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Are you sure you want to power off the device?',
                style: context.textTheme.bodyLarge?.weight600,
              ),
              const SizedBox(height: 16),
              Text(
                isSlim
                    ? 'To turn Slim back on, place it on its Qi charging pad and hold the button for 5 seconds. A short press or a hold away from the charger will not turn it on.'
                    : 'This will put the device into sleep mode and you will need to press the button on the device to turn it back on. This is useful if you are not using the device for a long period of time and want to save battery.',
                style: context.textTheme.bodyMedium,
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Button(
                    wrapWidth: true,
                    label: 'Cancel',
                    type: ButtonType.text,
                    onPressed: () {
                      Navigator.of(context).pop();
                    },
                  ),
                  Button(
                    wrapWidth: true,
                    label: 'Power Off',
                    backgroundColor: AppColors.brandColorRed,
                    onPressed: () {
                      ref
                          .read(
                              bleDeviceCommunicationProvider(deviceId).notifier)
                          .sendCommand(DeviceCmdUtils.powerOff());
                      final router = GoRouter.of(context);
                      Navigator.of(context).pop();
                      router.goNamed(RouteNames.devices);
                    },
                  ),
                ],
              )
            ],
          ),
        ),
      ),
    );
  }
}
