import 'package:airspothealth/core/models/device_model.dart';
import 'package:airspothealth/core/providers/ble_saved_devices_provider.dart';
import 'package:airspothealth/features/devices/providers/device_battery_level_provider.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class DeviceBatteryLevelWidget extends ConsumerWidget {
  const DeviceBatteryLevelWidget({required this.deviceId, super.key});

  final String deviceId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    BatteryState batteryState = ref.watch(deviceBatteryLevelProvider(deviceId));

    if (batteryState.level != null && batteryState.level! > 100) {
      batteryState = batteryState.copyWith(level: null);
    }

    // batteryState = batteryState.copyWith(level: 0, isCharging: false);

    // create a battery level indicator
    // when tapped it will show a tooltip with the battery level

    debugPrint(
        'Battery level: ${batteryState.level}, isCharging: ${batteryState.isCharging}');

    final isSlim = ref.watch(bleSavedDevicesProvider).any((device) =>
        device.deviceId == deviceId &&
        device.deviceModel == DeviceModel.airspotSlim);
    final status = batteryState.chargeStatus;
    final percent =
        batteryState.level != null ? ' (${batteryState.level}%)' : '';
    final String message = switch (status) {
      SlimChargeStatus.charging => 'Charging$percent',
      SlimChargeStatus.onChargerNotCharging => (batteryState.level ?? 0) >= 95
          ? 'On charger — fully charged$percent'
          : 'On charger — not charging$percent',
      SlimChargeStatus.fault =>
        'Charger fault$percent. Lift Slim off the pad and place it back; '
            'if it keeps happening, let it cool down and contact support.',
      SlimChargeStatus.offCharger || null => batteryState.isCharging
          ? (isSlim ? 'Charging pad detected$percent' : 'Charging')
          : batteryState.level != null
              ? "${batteryState.level}%"
              : "Unknown",
    };
    // Full green fill only when actually charging; otherwise show real level.
    final fillAsCharging = status == null
        ? batteryState.isCharging
        : status == SlimChargeStatus.charging;
    final Widget? badge = switch (status) {
      SlimChargeStatus.fault =>
        const Icon(Icons.warning_amber_rounded, color: Colors.red, size: 16),
      SlimChargeStatus.onChargerNotCharging =>
        const Icon(Icons.bolt, color: Colors.grey, size: 16),
      SlimChargeStatus.charging =>
        const Icon(Icons.bolt, color: Colors.amberAccent, size: 16),
      SlimChargeStatus.offCharger => null,
      null => batteryState.isCharging
          ? const Icon(Icons.bolt, color: Colors.amberAccent, size: 16)
          : null,
    };
    return Tooltip(
      message: message,
      triggerMode: TooltipTriggerMode.tap,
      child: CustomPaint(
        painter:
            BatteryLevelIndicatorPainter(batteryState.level, fillAsCharging),
        child: Container(
          alignment: Alignment.topCenter,
          width: 40,
          height: 25,
          padding: EdgeInsets.only(top: 1, right: 4),
          child: badge,
        ),
      ),
    );
  }
}

class BatteryLevelIndicatorPainter extends CustomPainter {
  final int? batteryLevel;

  final bool isCharging;

  BatteryLevelIndicatorPainter(this.batteryLevel, this.isCharging);

  @override
  void paint(Canvas canvas, Size size) {
    final double borderWidth = 2.0;
    final double cornerRadius = 4.0;

    final Paint outlinePaint = Paint()
      ..style = PaintingStyle.stroke
      ..color = Colors.black
      ..strokeWidth = borderWidth;

    final Paint fillPaint = Paint()
      ..style = PaintingStyle.fill
      ..color = Colors.green;

    final Paint terminalPaint = Paint()
      ..style = PaintingStyle.fill
      ..color = Colors.black;

    // Define dimensions
    final double batteryWidth = size.width * 0.85;
    final double batteryHeight = size.height * 0.7;

    // Space between the battery body and the positive terminal
    final double terminalSpacing = 2;

    // Draw the main battery outline with rounded corners
    final RRect batteryBody = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, 0, batteryWidth, batteryHeight),
      Radius.circular(cornerRadius),
    );
    canvas.drawRRect(batteryBody, outlinePaint);

    // Draw the solid positive terminal
    final double terminalWidth =
        size.width - batteryWidth - terminalSpacing - 2;
    final double terminalHeight = size.height * 0.35;
    final RRect terminal = RRect.fromRectAndRadius(
      Rect.fromLTWH(
        batteryWidth + terminalSpacing, // Add spacing
        batteryHeight * 0.25, // Center the terminal vertically
        terminalWidth,
        terminalHeight,
      ),
      Radius.circular(cornerRadius / 2),
    );
    canvas.drawRRect(terminal, terminalPaint);

    // Draw the battery fill level
    if (isCharging || (batteryLevel != null && batteryLevel! > 0)) {
      final double fillWidth = isCharging
          ? batteryWidth - borderWidth * 2
          : ((batteryLevel! / 100) * (batteryWidth - borderWidth * 2));
      final RRect fillRect = RRect.fromRectAndRadius(
        Rect.fromLTWH(
          borderWidth,
          borderWidth,
          fillWidth,
          batteryHeight - borderWidth * 2,
        ),
        Radius.circular(cornerRadius / 2), // Smaller rounding for fill
      );
      canvas.drawRRect(fillRect, fillPaint);
    }

    if (!isCharging && batteryLevel == null) {
      final TextPainter textPainter = TextPainter(
        text: TextSpan(
          text: "?",
          style: TextStyle(
            color: Colors.black,
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();

      textPainter.paint(
        canvas,
        Offset(
          size.width / 2 - textPainter.width / 2 - 2,
          size.height / 2 - textPainter.height / 2 - 2,
        ),
      );
    }

    if (!isCharging && batteryLevel == 0) {
      // show Low text
      final TextPainter textPainter = TextPainter(
        text: TextSpan(
          text: "Low",
          style: TextStyle(
            color: Colors.red,
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();

      textPainter.paint(
        canvas,
        Offset(
          size.width / 2 - textPainter.width / 2 - 2,
          size.height / 2 - textPainter.height / 2 - 3,
        ),
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return oldDelegate is! BatteryLevelIndicatorPainter ||
        oldDelegate.batteryLevel != batteryLevel ||
        oldDelegate.isCharging != isCharging;
  }
}
