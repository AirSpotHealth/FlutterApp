import 'package:airspothealth/core/models/device_data.dart';
import 'package:airspothealth/core/models/device_data_type.dart';
import 'package:airspothealth/core/providers/isar_service_provider.dart';
import 'package:isar_plus/isar_plus.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'latest_device_data_provider.g.dart';

/// Provider that returns the latest DeviceData entry for a device
/// This includes CO2, temperature, and humidity when available
@Riverpod(keepAlive: true)
DeviceData? latestDeviceData(Ref ref, String deviceId) {
  return ref.read(isarServiceProvider).read<DeviceData?>((isar) {
    final latestData = isar.deviceDatas
        .where()
        .deviceIdEqualTo(deviceId)
        .typeEqualTo(DeviceDataType.co2.index)
        .sortByDateTimeDesc()
        .findFirst();
    return latestData;
  });
}
