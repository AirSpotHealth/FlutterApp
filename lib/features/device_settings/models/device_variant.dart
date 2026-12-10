enum DeviceVariant {
  scd40,
  scd41,
  unknown,
  stcc4;

  static DeviceVariant fromValue(int value) {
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
