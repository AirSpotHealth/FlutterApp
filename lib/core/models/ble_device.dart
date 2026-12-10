import 'package:airspothealth/core/models/device_capabilities.dart';
import 'package:airspothealth/core/models/device_model.dart';
import 'package:airspothealth/core/models/device_settings.dart';
import 'package:airspothealth/core/services/isar_service.dart';
import 'package:material_ui/material_ui.dart';
import 'package:isar_plus/isar_plus.dart';

part 'ble_device.g.dart';

@Collection(ignore: {'copyWith'})
class BleDevice {
  BleDevice({
    required this.deviceId,
    required this.name,
    required this.address,
    required this.platform,
    this.alias,
    this.firmwareVersion = '-.-.-',
    this.lastFetchedStartDate,
    this.lastFetchedEndDate,
    this.deviceModelValue,
  });

  @Id()
  final String deviceId;

  @Index()
  final String name;

  @Index()
  final String address;

  final DateTime createdAt = DateTime.now();

  final DateTime lastConnectedAt = DateTime.now();

  final String platform;

  final String? alias;

  final String firmwareVersion;

  final DateTime? lastFetchedStartDate;
  final DateTime? lastFetchedEndDate;

  /// Stored as int index so Isar can persist it natively.
  /// Read via the [deviceModel] getter below.
  final int? deviceModelValue;

  /// Computed from [deviceModelValue]. Not stored directly in Isar.
  @ignore
  DeviceModel? get deviceModel =>
      deviceModelValue != null ? DeviceModel.values[deviceModelValue!] : null;

  BleDevice copyWith({
    String? deviceId,
    String? name,
    String? address,
    String? platform,
    String? alias,
    String? firmwareVersion,
    DateTime? lastFetchedStartDate,
    DateTime? lastFetchedEndDate,
    int? deviceModelValue,
    bool clearFetchDates = false,
  }) {
    return BleDevice(
      deviceId: deviceId ?? this.deviceId,
      name: name ?? this.name,
      address: address ?? this.address,
      platform: platform ?? this.platform,
      alias: alias ?? this.alias,
      firmwareVersion: firmwareVersion ?? this.firmwareVersion,
      lastFetchedStartDate: clearFetchDates
          ? null
          : lastFetchedStartDate ?? this.lastFetchedStartDate,
      lastFetchedEndDate: clearFetchDates
          ? null
          : lastFetchedEndDate ?? this.lastFetchedEndDate,
      deviceModelValue: deviceModelValue ?? this.deviceModelValue,
    );
  }

  @ignore
  DeviceSettings? get settings => IsarService().read<DeviceSettings?>((isar) =>
      isar.deviceSettings.where().deviceIdEqualTo(deviceId).findFirst());

  /// Get device capabilities based on device model
  /// Defaults to Screen capabilities if model is unknown or null (backward compatibility)
  @ignore
  DeviceCapabilities get capabilities {
    final model = deviceModel ?? DeviceModel.fromDeviceName(name);
    return DeviceCapabilities.fromModel(model);
  }

  @override
  String toString() {
    return 'BleDevice{deviceId: $deviceId, name: $name, address: $address, platform: $platform, alias: $alias, firmwareVersion: $firmwareVersion, deviceModel: $deviceModel, lastFetchedStartDate: $lastFetchedStartDate, lastFetchedEndDate: $lastFetchedEndDate}';
  }

  @ignore
  DateTimeRange? get lastFetchedDateTimeRange {
    if (lastFetchedStartDate == null || lastFetchedEndDate == null) {
      return null;
    }

    return DateTimeRange(
      start: lastFetchedStartDate!,
      end: lastFetchedEndDate!,
    );
  }
}
