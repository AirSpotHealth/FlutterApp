import 'package:airspothealth/features/device_settings/models/setting_item.dart';
import 'package:airspothealth/features/device_settings/widgets/device_setting_feedback.dart';
import 'package:airspothealth/features/device_settings/widgets/setting_item_widget.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Device settings destinations that require a live Bluetooth connection.
class ConnectedSettingLink extends ConsumerWidget {
  const ConnectedSettingLink(
      {required this.deviceId, required this.item, super.key});

  final String deviceId;
  final SettingItem item;

  @override
  Widget build(BuildContext context, WidgetRef ref) => SettingItemWidget(
        item: item,
        onTap: () {
          if (!checkSettingConnection(ref, deviceId,
              message: 'Device not connected')) {
            return;
          }
          final route = item.route;
          if (route != null) {
            context.pushNamed(route, pathParameters: {'deviceId': deviceId});
          }
        },
      );
}
