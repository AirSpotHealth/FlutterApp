import 'dart:async';
import 'package:airspothealth/core/utils/user_facing_error.dart';
import 'slim_dfu_service.dart';
import 'slim_update_verification.dart';
import 'package:airspothealth/features/devices/providers/device_battery_level_provider.dart';

/// Slim refuses update writes below 3.6 V (firmware ota_service.c), which is
/// about 34% on the app's battery scale. Ask for 40% so the voltage dip during
/// the Bluetooth transfer does not trip the device-side check.
const slimMinUpdateBatteryPercent = 40;

/// Screen keeps its historical app-side threshold.
const screenMinUpdateBatteryPercent = 20;

String _slimNeedsCharge(int? level) =>
    'Slim needs at least $slimMinUpdateBatteryPercent% battery to start an update'
    '${level != null ? ' — it is at $level% now' : ''}. ';

/// Message to show instead of starting an update, or null if battery is OK.
/// Unknown levels are allowed through; the device makes the final check.
String? updateBatteryBlocker(BatteryState battery, {required bool slim}) {
  final level = battery.level;
  if (level == null) return null;
  if (slim) {
    if (level >= slimMinUpdateBatteryPercent || battery.batteryCharging) {
      return null;
    }
    return '${_slimNeedsCharge(level)}Charge it on its pad first.';
  }
  if (level >= screenMinUpdateBatteryPercent || battery.isCharging) return null;
  return 'Battery too low for updating. Please connect charger.';
}

UserFacingError firmwareUpdateError(Object error,
    {bool slim = false,
    bool installationConfirmed = false,
    int? batteryLevel}) {
  if (error is UserFacingError) return error;
  if (installationConfirmed || error is SlimUpdateHealthException) {
    return UserFacingError('Update installed — reconnect needed',
        'The firmware was installed, but we could not finish checking your device. Keep it powered, reconnect, and check that live readings return. If they do not, contact support.',
        cause: error, retryable: false);
  }
  if (error is SlimDfuException) {
    return switch (error.failure) {
      SlimDfuFailure.rolledBack => UserFacingError('Previous firmware restored',
          'Slim could not complete its startup checks and returned to its previous firmware. Reconnect and check your readings. Contact support before trying this update again.',
          cause: error, retryable: false),
      SlimDfuFailure.previousImageActive => UserFacingError(
          'Update not installed',
          'Slim is still using its previous firmware. Charge it, reconnect, and try the update again.',
          cause: error),
      _ => UserFacingError('Update could not be confirmed',
          'Keep Slim powered and reconnect to check its firmware version and live readings. If it does not reconnect, contact support.',
          cause: error, retryable: false),
    };
  }
  final detail = error.toString().toLowerCase();
  // Slim rejects writes with MCUmgr EBADSTATE (6) if battery voltage is low
  // OR cannot be read. The native plugin currently exposes localized strings.
  // Do not classify an arbitrary "6" or another device's bad state as battery.
  if (slim &&
      (detail.contains('bad state (rc: 6)') ||
          detail.trim() == 'bad state' ||
          detail.contains('mgmt_err_ebadstate') ||
          detail.contains('low battery') ||
          detail.contains('battery too low'))) {
    return UserFacingError('Charge Slim before updating',
        '${_slimNeedsCharge(batteryLevel)}Leave it on its charging pad until it reaches $slimMinUpdateBatteryPercent%, then reconnect and try again. If this keeps happening after charging, contact support.',
        cause: error);
  }
  if (error is FormatException) {
    return UserFacingError('Firmware file cannot be used',
        'Choose a compatible firmware file for this device, or download the update again from the app.',
        cause: error);
  }
  if (error is TimeoutException ||
      detail.contains('timed out') ||
      detail.contains('timeout')) {
    return UserFacingError('Update connection timed out',
        'Keep the device powered and close to your phone. Reconnect and check its firmware version before trying again.',
        cause: error);
  }
  if (detail.contains('connect to the device') ||
      detail.contains('disconnected')) {
    return UserFacingError('Connect your device',
        'Keep the device close to your phone and reconnect before starting the update.',
        cause: error);
  }
  return UserFacingError('Update could not be completed',
      'Keep the device powered and close to your phone. Check your internet and Bluetooth connections, then reconnect and try again. If it still fails, contact support.',
      cause: error);
}
