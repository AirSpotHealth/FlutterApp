import 'package:airspothealth/core/providers/ble_device_communication_provider.dart';
import 'package:airspothealth/core/utils/device_cmd_utils.dart';
import 'package:airspothealth/features/device_settings/models/progress_model.dart';
import 'package:material_ui/material_ui.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'device_variant_provider.g.dart';

enum DeviceVariant {
  scd40,
  scd41,
  unknown,
  stcc4;

  static DeviceVariant fromValue(int value) {
    debugPrint('DeviceVariant: $value');
    switch (value) {
      case 0:
        return DeviceVariant.scd40;
      case 1:
        return DeviceVariant.scd41;
      case 2:
        return DeviceVariant.stcc4;
      default:
        return DeviceVariant.unknown;
    }
  }

  String get name {
    switch (this) {
      case DeviceVariant.scd40:
        return 'SCD40';
      case DeviceVariant.scd41:
        return 'SCD41';
      case DeviceVariant.stcc4:
        return 'STCC4';
      default:
        return 'Unknown';
    }
  }
}

@Riverpod(name: 'deviceVariantProvider', keepAlive: true)
class DeviceVariantNotifier extends _$DeviceVariantNotifier {
  @override
  AsyncProgressValue<DeviceVariant> build(String deviceId) {
    return AsyncNone<DeviceVariant>();
  }

  void setDeviceVariant(DeviceVariant deviceVariant) {
    state = AsyncSuccess<DeviceVariant>(deviceVariant);
  }

  void getDeviceVariant() {
    state =
        AsyncInProgress<DeviceVariant>(0.5, message: 'Getting device variant');
    ref
        .read(bleDeviceCommunicationProvider(deviceId).notifier)
        .sendCommand(DeviceCmdUtils.getDeviceVariant());

    /// add a 30 second timeout
    Future.delayed(const Duration(seconds: 30), () {
      if (state is AsyncInProgress) {
        state = AsyncFailure<DeviceVariant>('Failed to get device variant');
      }
    });
  }

  void resetDeviceVariant() {
    state = AsyncNone<DeviceVariant>();
  }
}
