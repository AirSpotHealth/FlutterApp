import 'package:airspothealth/features/device_graph/providers/ble_device_provider.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class DeviceSettingsNameWidget extends ConsumerWidget {
  const DeviceSettingsNameWidget(
      {required this.deviceId, this.suffixText = 'Settings', super.key});

  final String deviceId;

  final String suffixText;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final name = ref.watch(savedDeviceProvider(deviceId)
        .select((device) => device?.alias ?? device?.name));
    return Text(name == null ? suffixText : '$name $suffixText');
  }
}
