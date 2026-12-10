import 'package:airspothealth/features/device_settings/providers/sensor_error_provider.dart';
import 'package:airspothealth/core/models/device_settings.dart';
import 'package:airspothealth/core/providers/ble_device_communication_provider.dart';
import 'package:airspothealth/core/providers/device_settings_provider.dart';
import 'package:airspothealth/core/utils/app_utils.dart';
import 'package:airspothealth/core/utils/constants.dart';
import 'package:airspothealth/core/utils/extensions.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class DeviceValueWidget extends ConsumerWidget {
  const DeviceValueWidget({required this.deviceId, super.key});

  final String deviceId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isPreparing =
        ref.watch(sensorErrorProvider(deviceId))?.isPreparing == true;
    final liveValue = ref.watch(bleDeviceCommunicationProvider(deviceId));
    final deviceValue = isPreparing ? null : liveValue;
    final DeviceSettings deviceSettings =
        ref.watch(deviceSettingsProvider(deviceId));

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          "${Constants.co2Text} ",
          style: context.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
            color: deviceSettings.getValueColor(deviceValue),
          ),
        ),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          transitionBuilder: (Widget child, Animation<double> animation) {
            return ScaleTransition(scale: animation, child: child);
          },
          child: Text(
            deviceValue != null
                ? "${AppUtils.getDisplayCO2Value(deviceValue!)} ppm"
                : '------',
            key: ValueKey<String>(deviceValue?.toString() ?? '------'),
            style: context.textTheme.titleLarge?.copyWith(
              color: deviceSettings.getValueColor(deviceValue),
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }
}
