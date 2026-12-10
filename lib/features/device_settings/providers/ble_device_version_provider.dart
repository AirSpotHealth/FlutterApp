import 'package:airspothealth/core/services/device_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'ble_device_version_provider.g.dart';

@riverpod
String? bleDeviceVersion(Ref ref, String deviceId) {
  return ref
      .watch(deviceRepositoryProvider(deviceId))
      .savedDevice()
      ?.firmwareVersion;
}
