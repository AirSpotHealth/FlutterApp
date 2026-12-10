import 'package:airspothealth/features/device_settings/widgets/device_setting_feedback.dart';
import 'package:airspothealth/core/providers/device_settings_provider.dart';
import 'package:airspothealth/core/utils/extensions.dart';
import 'package:airspothealth/core/widgets/button.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class CalibrationTargetWidget extends ConsumerStatefulWidget {
  const CalibrationTargetWidget({
    required this.deviceId,
    required this.calibrationTarget,
    this.nativeFrc = false,
    super.key,
  });

  final String deviceId;

  final int calibrationTarget;
  final bool nativeFrc;

  @override
  ConsumerState<CalibrationTargetWidget> createState() =>
      _CalibrationTargetWidgetState();
}

class _CalibrationTargetWidgetState
    extends ConsumerState<CalibrationTargetWidget> {
  late final TextEditingController calibrationValueController =
      TextEditingController()..text = widget.calibrationTarget.toString();

  @override
  void dispose() {
    calibrationValueController.dispose();
    super.dispose();
  }

  void _submitTarget() {
    final value = calibrationValueController.text;

    if (value.isEmpty) return;

    final validationError = _validateInput(value);
    if (validationError != null) return;

    final int calibrationValue = int.parse(value);
    context.saveDeviceSetting(
        ref
            .read(deviceSettingsProvider(widget.deviceId).notifier)
            .setCalibrationTarget(calibrationValue),
        success: 'Calibration target updated to $calibrationValue');
  }

  String? _validateInput(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter a calibration target';
    }

    final target = int.tryParse(value);
    if (target == null) {
      return 'Please enter a valid number';
    }

    if (target < (widget.nativeFrc ? 0 : 1)) {
      return 'Please enter a positive number greater than 0';
    }

    if (target > (widget.nativeFrc ? 32000 : 1000)) {
      return widget.nativeFrc
          ? 'Enter a reference from 0 to 32000 ppm'
          : 'Please enter a number no greater than 1000';
    }

    return null;
  }

  @override
  void didUpdateWidget(covariant CalibrationTargetWidget oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.calibrationTarget != widget.calibrationTarget) {
      calibrationValueController.text = widget.calibrationTarget.toString();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Expanded(
              child: TextFormField(
                controller: calibrationValueController,
                decoration: InputDecoration(
                  labelText: widget.nativeFrc
                      ? 'Reference CO₂ (ppm)'
                      : 'Calibration Target',
                  labelStyle: context.textTheme.bodyMedium?.copyWith(
                    color: context.theme.colorScheme.onSurface,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(color: Colors.grey.shade300),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(color: Colors.grey.shade300),
                  ),
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  helperMaxLines: 3,
                  helperStyle: context.textTheme.bodySmall?.copyWith(
                    color: Colors.black,
                  ),
                  suffixIcon: Padding(
                    padding: EdgeInsets.all(4),
                    child: Button(
                      wrapWidth: true,
                      height: 40,
                      onPressed: _submitTarget,
                      label: widget.nativeFrc ? 'Set' : 'SET',
                    ),
                  ),
                ),
                onTapOutside: (_) => FocusScope.of(context).unfocus(),
                validator: _validateInput,
                autovalidateMode: AutovalidateMode.onUserInteraction,
                style: context.textTheme.bodyMedium?.weight700,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                keyboardType: TextInputType.numberWithOptions(
                    signed: true, decimal: true),
                textInputAction: TextInputAction.done,
              ),
            ),
            if (!widget.nativeFrc) const SizedBox(width: 12),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          widget.nativeFrc
              ? 'Enter the known CO₂ concentration of your reference air in ppm. Do not guess the outdoor value. This reference is used only for forced recalibration.'
              : "You can set the CO2 level of the air where calibration takes place. If unknown, 420-450 is typical for outdoors. This value is used for manual or automatic calibration.",
          style: context.textTheme.bodySmall,
        ),
      ],
    );
  }
}
