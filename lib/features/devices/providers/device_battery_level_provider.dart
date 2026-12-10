import 'package:airspothealth/core/models/device_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final deviceBatteryLevelProvider =
    NotifierProvider.family<_DeviceBatteryLevelNotifier, BatteryState, String>(
        _DeviceBatteryLevelNotifier.new);

class _DeviceBatteryLevelNotifier extends FamilyNotifier<BatteryState, String> {
  String get deviceId => arg;

  @override
  BatteryState build(arg) {
    return BatteryState(null, false);
  }

  void updateBatteryLevel(BatteryState batteryLevel) {
    state = batteryLevel;
  }
}

/// Slim battery-charger state from the nPM1100 CHG/ERR pins (fw >= 0.22.11).
/// `isCharging` alone only means the Qi receiver output is on ("on a pad").
enum SlimChargeStatus {
  /// Not on a working charging pad.
  offCharger,

  /// On a pad and the battery is actually charging.
  charging,

  /// On a pad but the battery is not charging (full, or the pad cannot
  /// deliver enough power).
  onChargerNotCharging,

  /// The charger chip reports a fault (e.g. battery too hot/cold, timeout).
  fault;

  /// Decodes payload byte 6 of 0x20/0x46 frames; null on older firmware.
  static SlimChargeStatus? fromFrame(List<int> data) {
    if (data.length < 8 || data[6] & 0x80 == 0) return null;
    final flags = data[6];
    if (flags & 0x02 != 0) return fault;
    if (flags & 0x01 != 0) return charging;
    return data[5] == 0x01 ? onChargerNotCharging : offCharger;
  }
}

class BatteryState {
  final int? level;
  final bool isCharging;

  /// Real charger state when the firmware reports it, else null.
  final SlimChargeStatus? chargeStatus;

  /// True when the device has entered low-battery lockout: it is shutting down
  /// BLE/sensors and will only resume after charging back up. The app should
  /// show a "low battery — charging required" state, not a disconnect error.
  final bool lowBatteryLockout;

  const BatteryState(this.level, this.isCharging,
      {this.lowBatteryLockout = false, this.chargeStatus});

  /// True when the battery is known (or, on older firmware, assumed) to be
  /// charging: nPM status when available, else the Qi pad signal.
  bool get batteryCharging => chargeStatus == null
      ? isCharging
      : chargeStatus == SlimChargeStatus.charging;

  /// A disconnect resets the level to unknown. Wait for an observed edge so
  /// reconnecting to a device already on power doesn't announce it again.
  bool startedChargingAfter(BatteryState previous, DeviceModel model) {
    if (previous.level == null ||
        previous.lowBatteryLockout ||
        lowBatteryLockout) {
      return false;
    }
    if (model == DeviceModel.airspotSlim) {
      return previous.chargeStatus != null &&
          previous.chargeStatus != SlimChargeStatus.charging &&
          chargeStatus == SlimChargeStatus.charging;
    }
    return model == DeviceModel.airspotScreen &&
        !previous.isCharging &&
        isCharging;
  }

  BatteryState copyWith(
      {int? level,
      bool? isCharging,
      bool? lowBatteryLockout,
      SlimChargeStatus? chargeStatus}) {
    return BatteryState(
      level ?? this.level,
      isCharging ?? this.isCharging,
      lowBatteryLockout: lowBatteryLockout ?? this.lowBatteryLockout,
      chargeStatus: chargeStatus ?? this.chargeStatus,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is BatteryState &&
        other.level == level &&
        other.isCharging == isCharging &&
        other.lowBatteryLockout == lowBatteryLockout &&
        other.chargeStatus == chargeStatus;
  }

  @override
  int get hashCode =>
      level.hashCode ^
      isCharging.hashCode ^
      lowBatteryLockout.hashCode ^
      chargeStatus.hashCode;

  @override
  String toString() => 'BatteryState(level: $level, isCharging: $isCharging, '
      'lowBatteryLockout: $lowBatteryLockout, chargeStatus: $chargeStatus)';
}
