import 'package:airspothealth/features/device_settings/models/device_variant.dart';
export 'package:airspothealth/features/device_settings/models/device_variant.dart';
import 'package:airspothealth/core/providers/ble_device_communication_provider.dart';
import 'package:airspothealth/core/utils/device_cmd_utils.dart';
import 'package:airspothealth/features/device_settings/models/progress_model.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'device_variant_provider.g.dart';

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
