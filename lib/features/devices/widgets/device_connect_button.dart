import 'package:airspothealth/core/theme/app_colors.dart';
import 'package:airspothealth/core/widgets/tappable_widget.dart';
import 'package:airspothealth/features/add_device/providers/ble_device_connection_provider.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class DeviceConnectButton extends ConsumerWidget {
  const DeviceConnectButton(
      {required this.deviceId, this.showConnectingLabel = false, super.key});

  final String deviceId;
  final bool showConnectingLabel;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bleDevice = ref.watch(bleDeviceConnectionProvider(deviceId));

    if (bleDevice == BluetoothBondState.bonded) {
      return const Text('Connected',
          style: TextStyle(color: AppColors.primaryColor));
    }
    final connecting = bleDevice == BluetoothBondState.bonding;
    if (connecting && !showConnectingLabel) {
      return const CupertinoActivityIndicator();
    }
    final label = Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
          color: AppColors.primaryColor,
          borderRadius: BorderRadius.circular(5)),
      child: Text(connecting ? 'Connecting...' : 'Connect',
          style: const TextStyle(color: Colors.white)),
    );
    if (connecting) return label;
    return TappableWidget(
        onTap: () =>
            ref.read(bleDeviceConnectionProvider(deviceId).notifier).connect(),
        child: label);
  }
}
