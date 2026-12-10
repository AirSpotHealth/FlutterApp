import 'package:airspothealth/core/models/device_data.dart';
import 'package:airspothealth/core/models/device_data_type.dart';
import 'package:airspothealth/core/services/isar_service.dart';
import 'package:isar_plus/isar_plus.dart';

class DeviceReadingsRepository {
  DeviceReadingsRepository(this._storage, this.deviceId);
  final IsarService _storage;
  final String deviceId;

  void save(DeviceData reading) =>
      _storage.write((isar) => isar.deviceDatas.put(reading));

  int? latestValue() => _storage.read((isar) => isar.deviceDatas
      .where()
      .deviceIdEqualTo(deviceId)
      .typeEqualTo(DeviceDataType.co2.index)
      .sortByDateTimeDesc()
      .findFirst()
      ?.value);

  List<int> windowEndingWith(DeviceData reading) {
    final recent = _storage.read((isar) => isar.deviceDatas
        .where()
        .deviceIdEqualTo(deviceId)
        .typeEqualTo(DeviceDataType.co2.index)
        .sortByDateTimeDesc()
        .findAll(limit: 40));
    final previous = recent
        .where((entry) => entry.id != reading.id)
        .take(39)
        .map((entry) => entry.value)
        .toList();
    return [...previous.reversed, reading.value];
  }
}
