import 'package:airspothealth/core/models/battery_state.dart';
export 'package:airspothealth/core/models/battery_state.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'device_battery_level_provider.g.dart';

@Riverpod(name: 'deviceBatteryLevelProvider', keepAlive: true)
class DeviceBatteryLevelNotifier extends _$DeviceBatteryLevelNotifier {
  String get deviceId => arg;

  @override
  BatteryState build(String arg) {
    return BatteryState(null, false);
  }

  void updateBatteryLevel(BatteryState batteryLevel) {
    state = batteryLevel;
  }
}
