import 'package:airspothealth/core/theme/app_colors.dart';
import 'package:airspothealth/core/utils/constants.dart';
import 'package:airspothealth/core/utils/extensions.dart';
import 'package:airspothealth/core/widgets/button.dart';
import 'package:airspothealth/features/device_settings/providers/co2_zone_settings_provider.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

const int kMinValue = 400;
const int kMaxValue = 4000;
const int kStepSize = 50;

class Co2PpmRangePickerWidget extends ConsumerWidget {
  const Co2PpmRangePickerWidget({
    required this.deviceId,
    this.useAmberLabels = false,
    super.key,
  });

  final String deviceId;

  final bool useAmberLabels;

  static final _ppmValues = List<int>.generate(
    ((kMaxValue - kMinValue) ~/ kStepSize) + 1,
    (index) => kMinValue + index * kStepSize,
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final editor = co2ZoneSettingsProvider(deviceId);
    final state = ref.watch(editor);
    final actions = ref.read(editor.notifier);
    final green = state.draft.greenUpperLimit;
    final yellow = state.draft.yellowUpperLimit;
    Future<void> save() async {
      try {
        await actions.save();
        if (context.mounted) {
          context.showSnackBar('CO₂ PPM Zones updated successfully');
        }
      } on ArgumentError {
        if (context.mounted) {
          context.showSnackBar(
              'Green ${Constants.co2Text} must be less than ${useAmberLabels ? 'amber' : 'yellow'} ${Constants.co2Text}');
        }
      } catch (_) {
        if (context.mounted) {
          context.showSnackBar(
              'Could not save CO₂ zones. Reconnect and try again.');
        }
      }
    }

    final submit = state.saving || state.draft == state.saved ? null : save;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Text(
            'CO₂ PPM Zones',
            style: context.textTheme.bodyMedium?.weight600,
          ),
        ),

        // Visual indicator
        SizedBox(
          width: MediaQuery.of(context).size.width - 32 - 16,
          height: 30,
          child: CustomPaint(
            painter: _CO2PPMRangePainter(
              yellowValue: green,
              redValue: yellow,
            ),
          ),
        ),
        const SizedBox(height: 16),

        // Green zone dropdown
        Row(
          children: [
            Expanded(
              child: _ZoneValueDropdown(
                currentValue: green,
                label: useAmberLabels
                    ? 'Green → amber limit'
                    : 'Green Zone (Up to)',
                values: _ppmValues,
                valueColor: AppColors.brandColorGreen,
                onValueChanged: state.saving
                    ? null
                    : (int newValue) {
                        if (newValue >= yellow) {
                          context.showSnackBar(
                              'Green zone must be below the ${useAmberLabels ? 'amber' : 'yellow'} zone');
                          return;
                        }

                        actions.edit(greenUpperLimit: newValue);
                      },
              ),
            ),
            const SizedBox(width: 12),
            Button(
              wrapWidth: true,
              onPressed: submit,
              child: const Text('Set'),
            ),
          ],
        ),
        const SizedBox(height: 16),
        // Yellow zone dropdown
        Row(
          children: [
            Expanded(
              child: _ZoneValueDropdown(
                currentValue: yellow,
                label: useAmberLabels
                    ? 'Amber → red limit'
                    : 'Yellow Zone (Up to)',
                values: _ppmValues,
                valueColor: AppColors.brandColorAmber,
                onValueChanged: state.saving
                    ? null
                    : (int newValue) {
                        if (newValue <= green) {
                          context.showSnackBar(
                              '${useAmberLabels ? 'Amber' : 'Yellow'} zone must be above the green zone');
                          return;
                        }

                        actions.edit(yellowUpperLimit: newValue);
                      },
              ),
            ),
            const SizedBox(width: 12),
            Button(
              wrapWidth: true,
              onPressed: submit,
              child: const Text('Set'),
            ),
          ],
        ),

        const SizedBox(height: 16),
        _buildLegend(),
      ],
    );
  }

  Widget _buildLegend() {
    return Row(
      children: [
        _buildLegendItem('Good', AppColors.brandColorGreen),
        const SizedBox(width: 16),
        _buildLegendItem('Warning', AppColors.brandColorAmber),
        const SizedBox(width: 16),
        _buildLegendItem('Alert', AppColors.brandColorRed),
      ],
    );
  }

  Widget _buildLegendItem(String label, Color color) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey[700],
          ),
        ),
      ],
    );
  }
}

class _ZoneValueDropdown extends StatelessWidget {
  final int currentValue;
  final String label;
  final List<int> values;
  final Color valueColor;
  final ValueChanged<int>? onValueChanged;

  const _ZoneValueDropdown({
    required this.currentValue,
    required this.label,
    required this.values,
    required this.valueColor,
    required this.onValueChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                color: valueColor,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: context.textTheme.bodyMedium?.weight600,
            ),
          ],
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey.shade300),
            borderRadius: BorderRadius.circular(8),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<int>(
              value: currentValue,
              isExpanded: true,
              icon: const Icon(Icons.arrow_drop_down),
              style: context.textTheme.bodyMedium,
              items: [
                if (!values.contains(currentValue))
                  DropdownMenuItem<int>(
                      value: currentValue,
                      enabled: false,
                      child: Text('$currentValue ppm')),
                for (final value in values)
                  DropdownMenuItem<int>(
                      value: value, child: Text('$value ppm')),
              ],
              onChanged: onValueChanged == null
                  ? null
                  : (int? newValue) {
                      if (newValue != null) {
                        onValueChanged!(newValue);
                      }
                    },
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Select a value between $kMinValue and $kMaxValue ppm',
          style: context.textTheme.bodySmall?.copyWith(
            color: Colors.grey.shade600,
          ),
        ),
      ],
    );
  }
}

class _CO2PPMRangePainter extends CustomPainter {
  _CO2PPMRangePainter({required this.yellowValue, required this.redValue});

  final int yellowValue;
  final int redValue;

  @override
  void paint(Canvas canvas, Size size) {
    // Three rectangles for the green, yellow and red zones in a row
    final greenRect = Rect.fromLTWH(0, 0, size.width / 3, size.height - 24);
    final yellowRect =
        Rect.fromLTWH(size.width / 3, 0, size.width / 3, size.height - 24);
    final redRect =
        Rect.fromLTWH(size.width * 2 / 3, 0, size.width / 3, size.height - 24);

    final greenPaint = Paint()
      ..color = AppColors.brandColorGreen
      ..style = PaintingStyle.fill;
    final yellowPaint = Paint()
      ..color = AppColors.brandColorAmber
      ..style = PaintingStyle.fill;
    final redPaint = Paint()
      ..color = AppColors.brandColorRed
      ..style = PaintingStyle.fill;

    // Draw the rectangles
    canvas.drawRect(greenRect, greenPaint);
    canvas.drawRect(yellowRect, yellowPaint);
    canvas.drawRect(redRect, redPaint);

    // Draw divider lines
    final linePaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    canvas.drawLine(
      Offset(yellowRect.left, 0),
      Offset(yellowRect.left, size.height - 24),
      linePaint,
    );
    canvas.drawLine(
      Offset(redRect.left, 0),
      Offset(redRect.left, size.height - 24),
      linePaint,
    );

    // Create text painters
    final yellowTextPainter = TextPainter(
      text: TextSpan(
        text: '$yellowValue ppm',
        style: const TextStyle(
          color: Colors.black87,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
      textDirection: TextDirection.ltr,
      textAlign: TextAlign.center,
    );

    final redTextPainter = TextPainter(
      text: TextSpan(
        text: '$redValue ppm',
        style: const TextStyle(
          color: Colors.black87,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
      textDirection: TextDirection.ltr,
      textAlign: TextAlign.center,
    );

    // Layout the text painters
    yellowTextPainter.layout();
    redTextPainter.layout();

    // Calculate text positions
    final yellowTextX = yellowRect.left - (yellowTextPainter.width / 2);
    final redTextX = redRect.left - (redTextPainter.width / 2);
    final textY = size.height - 20;

    // Draw the text
    yellowTextPainter.paint(canvas, Offset(yellowTextX, textY));
    redTextPainter.paint(canvas, Offset(redTextX, textY));
  }

  @override
  bool shouldRepaint(_CO2PPMRangePainter oldDelegate) {
    return yellowValue != oldDelegate.yellowValue ||
        redValue != oldDelegate.redValue;
  }
}
