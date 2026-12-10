import 'package:airspothealth/core/providers/ble_device_communication_provider.dart';
import 'package:airspothealth/core/utils/device_cmd_utils.dart';
import 'package:animated_icon/animated_icon.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class DeviceValueRefreshWidget extends ConsumerStatefulWidget {
  const DeviceValueRefreshWidget({required this.deviceId, super.key});

  final String deviceId;

  @override
  ConsumerState<ConsumerStatefulWidget> createState() =>
      _DeviceValueRefreshWidgetState();
}

class _DeviceValueRefreshWidgetState
    extends ConsumerState<DeviceValueRefreshWidget> {
  bool isRefreshing = false;

  @override
  Widget build(BuildContext context) {
    debugPrint('DeviceValueRefreshWidget build: $isRefreshing');

    if (isRefreshing) {
      return AnimateIcon(
        key: UniqueKey(),
        onTap: () {},
        iconType: IconType.continueAnimation,
        animateIcon: AnimateIcons.refresh,
        height: 24,
        width: 24,
      );
    }

    return AnimateIcon(
      key: UniqueKey(),
      onTap: _refreshValue,
      iconType: IconType.onlyIcon,
      animateIcon: AnimateIcons.refresh,
      height: 24,
      width: 24,
    );
  }

  void _refreshValue() {
    if (isRefreshing) {
      return;
    }

    ref
        .read(bleDeviceCommunicationProvider(widget.deviceId).notifier)
        .sendCommand(DeviceCmdUtils.refreshCO2());
    setState(() {
      isRefreshing = true;
    });

    Future.delayed(const Duration(seconds: 5), () {
      setState(() {
        isRefreshing = false;
      });
    });
  }
}
