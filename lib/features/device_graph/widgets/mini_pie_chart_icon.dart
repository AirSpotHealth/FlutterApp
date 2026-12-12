import 'zone_pie_painter.dart';

import 'package:airspothealth/core/models/zone_percentages.dart';
import 'package:material_ui/material_ui.dart';

/// A mini pie chart icon that shows actual zone data proportions
/// Used in the view mode toggle button to represent current data
/// Can be sized for different use cases (toggle button, larger displays, etc.)
class MiniPieChartIcon extends StatelessWidget {
  const MiniPieChartIcon({
    super.key,
    required this.zoneData,
    this.size = 24.0,
    this.showBorder = false,
    this.strokeWidth = 1.0,
  });

  final ZonePercentages? zoneData;
  final double size;
  final bool showBorder;
  final double strokeWidth;

  @override
  Widget build(BuildContext context) {
    // If no data, show a placeholder circle
    if (zoneData == null || zoneData!.totalDataPoints == 0) {
      return Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.grey.shade300,
          border: Border.all(
            color: Colors.grey.shade400,
            width: 1,
          ),
        ),
        child: Icon(
          Icons.pie_chart_outline_outlined,
          size: size * 0.6,
          color: Colors.grey.shade500,
        ),
      );
    }

    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: ZonePiePainter(
          greenPercentage: zoneData!.greenPercentage,
          yellowPercentage: zoneData!.yellowPercentage,
          redPercentage: zoneData!.redPercentage,
          background: const Color(0xFFF5F5F5),
          borderWidth: showBorder ? strokeWidth : null,
        ),
      ),
    );
  }
}
