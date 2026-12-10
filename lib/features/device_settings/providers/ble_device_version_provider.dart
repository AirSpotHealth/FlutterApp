import 'package:airspothealth/core/models/ble_device.dart';
import 'package:airspothealth/core/providers/isar_service_provider.dart';
import 'package:isar_plus/isar_plus.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'ble_device_version_provider.g.dart';

@riverpod
String? bleDeviceVersion(Ref ref, String deviceId) {
  return ref.read(isarServiceProvider).read((isar) {
    final device =
        isar.bleDevices.where().deviceIdEqualTo(deviceId).findFirst();

    return device?.firmwareVersion;
  });
}
