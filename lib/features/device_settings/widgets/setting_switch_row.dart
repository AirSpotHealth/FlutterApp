import 'package:airspothealth/core/utils/extensions.dart';
import 'package:airspothealth/features/add_device/providers/ble_device_connection_provider.dart';
import 'package:airspothealth/features/device_settings/models/setting_item.dart';
import 'package:airspothealth/features/device_settings/widgets/setting_item_widget.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class SettingSwitchRow extends StatelessWidget {
  const SettingSwitchRow(
      {super.key,
      required this.title,
      required this.asset,
      required this.value,
      required this.onChanged,
      this.linkLabel,
      this.onLinkPressed})
      : assert((linkLabel == null) == (onLinkPressed == null));

  final String title;
  final String asset;
  final bool value;
  final ValueChanged<bool> onChanged;
  final String? linkLabel;
  final VoidCallback? onLinkPressed;

  @override
  Widget build(BuildContext context) => SettingItemWidget(
        item: SettingItem(
            title: title,
            assetIcon: asset,
            suffixWidget: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (linkLabel != null) ...[
                  TextButton(
                      onPressed: onLinkPressed,
                      child: Text(linkLabel!,
                          style: TextStyle(
                              color: context.textTheme.bodyMedium?.color,
                              fontSize: 12,
                              decoration: TextDecoration.underline))),
                  const SizedBox(width: 12),
                ],
                SizedBox(
                    height: 24,
                    child: Switch(value: value, onChanged: onChanged)),
              ],
            )),
      );
}

bool checkSettingConnection(WidgetRef ref, String deviceId) {
  if (ref.read(bleDeviceConnectionProvider(deviceId).notifier).isConnected) {
    return true;
  }
  ref.context.showSnackBar('Device is not connected');
  Navigator.of(ref.context).pop();
  return false;
}
