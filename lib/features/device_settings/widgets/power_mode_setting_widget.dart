import 'package:airspothealth/features/device_settings/models/slim_settling_state.dart';
import 'package:airspothealth/features/device_settings/widgets/slim_measurement_icon.dart';
import 'package:airspothealth/core/models/device_model.dart';
import 'package:airspothealth/core/models/device_settings.dart';
import 'package:airspothealth/core/providers/device_settings_provider.dart';
import 'package:airspothealth/core/router/route_names.dart';
import 'package:airspothealth/core/utils/constants.dart';
import 'package:airspothealth/features/device_graph/providers/ble_device_provider.dart';
import 'package:airspothealth/features/device_settings/models/setting_item.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'connected_setting_link.dart';

class PowerModeSettingWidget extends ConsumerWidget {
  const PowerModeSettingWidget({
    super.key,
    required this.deviceId,
  });

  final String deviceId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final PowerMode powerMode =
        ref.watch(deviceSettingsProvider(deviceId).select((s) => s.powerMode));

    final device = ref.watch(bleDeviceProvider(deviceId));
    final nativeModes = device.deviceModel == DeviceModel.airspotSlim;
    return ConnectedSettingLink(
      deviceId: deviceId,
      item: SettingItem(
        title: nativeModes
            ? '${Constants.co2Text} measurement mode'
            : '${Constants.co2Text} reading rate',
        assetIcon: nativeModes ? null : powerMode.assetIcon,
        leadingWidget: nativeModes
            ? SlimMeasurementIcon(
                mode: SlimSettlingState.nativeTestModesSupported(
                        device.firmwareVersion)
                    ? powerMode
                    : null)
            : null,
        route: RouteNames.powerModeSettings,
      ),
    );
  }
}
