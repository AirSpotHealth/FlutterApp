import 'package:airspothealth/core/models/device_settings.dart';
import 'package:airspothealth/core/theme/app_colors.dart';
import 'package:airspothealth/core/utils/extensions.dart';
import 'package:material_ui/material_ui.dart';

class GraphLegends extends StatelessWidget {
  const GraphLegends({
    super.key,
    required this.thresholds,
  });

  final DeviceThresholds thresholds;

  @override
  Widget build(BuildContext context) {
    final items = [
      (AppColors.brandColorRed, '> ${thresholds.yellowUpperLimit}'),
      (
        AppColors.brandColorAmber,
        '${thresholds.greenUpperLimit} - ${thresholds.yellowUpperLimit}'
      ),
      (AppColors.brandColorGreen, '< ${thresholds.greenUpperLimit}'),
    ];

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (color, label) in items)
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Row(
              children: [
                Container(
                  width: 20,
                  height: 14,
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  margin: const EdgeInsets.only(right: 4),
                ),
                const SizedBox(width: 4),
                Text(label, style: context.textTheme.labelSmall),
                const SizedBox(width: 8),
              ],
            ),
          ),
      ],
    );
  }
}
