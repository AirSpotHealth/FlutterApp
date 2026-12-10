import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';

class ZonePiePainter extends CustomPainter {
  const ZonePiePainter(
      {required this.greenPercentage,
      required this.yellowPercentage,
      required this.redPercentage,
      this.background = const Color(0xFFEEEEEE),
      this.borderWidth});
  final int greenPercentage, yellowPercentage, redPercentage;
  final Color background;
  final double? borderWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.shortestSide / 2;
    final paint = Paint()..color = background;
    canvas.drawCircle(center, radius, paint);
    if (borderWidth != null) {
      canvas.drawCircle(
          center,
          radius,
          Paint()
            ..color = const Color(0xFFE0E0E0)
            ..style = PaintingStyle.stroke
            ..strokeWidth = borderWidth!);
    }
    if (radius <= 2) return;
    final bounds = Rect.fromCircle(center: center, radius: radius - 2);
    var start = -math.pi / 2;
    void slice(int percent, Color color) {
      if (percent <= 0) return;
      final angle = percent * 2 * math.pi / 100;
      canvas.drawArc(bounds, start, angle, true, paint..color = color);
      start += angle;
    }

    slice(greenPercentage, const Color(0xFF4CAF50));
    slice(yellowPercentage, const Color(0xFFFF9800));
    slice(redPercentage, const Color(0xFFF44336));
  }

  @override
  bool shouldRepaint(ZonePiePainter old) =>
      old.greenPercentage != greenPercentage ||
      old.yellowPercentage != yellowPercentage ||
      old.redPercentage != redPercentage ||
      old.background != background ||
      old.borderWidth != borderWidth;
}
