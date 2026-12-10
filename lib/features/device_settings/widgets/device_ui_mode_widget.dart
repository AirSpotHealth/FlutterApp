import 'package:airspothealth/features/device_settings/widgets/device_setting_feedback.dart';
import 'package:airspothealth/core/models/device_ui_mode.dart';
import 'package:airspothealth/core/providers/device_settings_provider.dart';
import 'package:airspothealth/core/theme/app_colors.dart';
import 'package:airspothealth/core/utils/assets.dart';
import 'package:airspothealth/core/utils/extensions.dart';
import 'package:airspothealth/core/widgets/button.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

extension _UIModeImage on UIMode {
  String get imagePath {
    switch (this) {
      case UIMode.plain:
        return Assets.plain;
      case UIMode.graph:
        return Assets.barGraph;
      case UIMode.bar:
        return Assets.colorBlocks;
    }
  }
}

class DeviceUIModeWidget extends ConsumerStatefulWidget {
  const DeviceUIModeWidget({
    super.key,
    required this.deviceId,
  });

  final String deviceId;
  @override
  ConsumerState<DeviceUIModeWidget> createState() => _DeviceUIModeWidgetState();
}

class _DeviceUIModeWidgetState extends ConsumerState<DeviceUIModeWidget> {
  int? _maxDraft;
  int? _minDraft;

  @override
  void didUpdateWidget(DeviceUIModeWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.deviceId != widget.deviceId) {
      _maxDraft = null;
      _minDraft = null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = deviceSettingsProvider(widget.deviceId);
    final (selectedMode, savedMax, savedMin) = ref.watch(
        settings.select((s) => (s.uiMode, s.graphMaxValue, s.graphMinValue)));
    final actions = ref.read(settings.notifier);
    final screen = MediaQuery.sizeOf(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Screen Mode',
          style: context.textTheme.bodyMedium?.weight600,
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: UIMode.values.map((mode) {
            final isSelected = selectedMode == mode;
            return GestureDetector(
              onTap: () =>
                  context.saveDeviceSetting(actions.setGraph(mode: mode)),
              child: Column(
                children: [
                  Container(
                    height: screen.height * 0.2,
                    width: screen.width / 3 - 16,
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: isSelected
                            ? AppColors.primaryColorDark
                            : Colors.grey.shade300,
                        width: isSelected ? 2.5 : 1.0,
                      ),
                      borderRadius: BorderRadius.circular(16),
                      color: isSelected
                          ? AppColors.primaryColorDark.withValues(alpha: 0.05)
                          : Colors.white,
                      boxShadow: isSelected
                          ? [
                              BoxShadow(
                                color: AppColors.primaryColorDark
                                    .withValues(alpha: 0.1),
                                blurRadius: 8,
                                spreadRadius: 2,
                              )
                            ]
                          : null,
                    ),
                    padding: const EdgeInsets.all(8),
                    child: Image.asset(
                      mode.imagePath,
                      fit: BoxFit.contain,
                      alignment: Alignment.center,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                    decoration: isSelected
                        ? BoxDecoration(
                            color: AppColors.primaryColorDark.withValues(
                              alpha: 0.1,
                            ),
                            borderRadius: BorderRadius.circular(20),
                          )
                        : null,
                    child: Text(
                      mode.displayName,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: isSelected
                            ? AppColors.primaryColorDark
                            : Colors.grey.shade600,
                        fontWeight:
                            isSelected ? FontWeight.w600 : FontWeight.w500,
                        fontSize: isSelected ? 15 : 14,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        ),
        if (selectedMode == UIMode.graph) ...[
          const SizedBox(height: 20),
          _GraphLimitEditor(
            isMinValue: false,
            currentValue: _maxDraft ?? savedMax,
            onValueChanged: (value) => setState(() => _maxDraft = value),
            onSave: () =>
                _saveLimit(minimum: false, value: _maxDraft ?? savedMax),
          ),
          const SizedBox(height: 12),
          _GraphLimitEditor(
            isMinValue: true,
            currentValue: _minDraft ?? savedMin,
            onValueChanged: (value) => setState(() => _minDraft = value),
            onSave: () =>
                _saveLimit(minimum: true, value: _minDraft ?? savedMin),
          ),
        ],
      ],
    );
  }

  Future<void> _saveLimit({required bool minimum, required int value}) async {
    final id = widget.deviceId;
    final actions = ref.read(deviceSettingsProvider(id).notifier);
    final saved = await context.saveDeviceSetting(
      minimum ? actions.setGraph(min: value) : actions.setGraph(max: value),
      success: 'Graph ${minimum ? 'Min' : 'Max'} Value set to $value',
    );
    if (!saved || !mounted || widget.deviceId != id) return;
    setState(() {
      if (minimum && _minDraft == value) _minDraft = null;
      if (!minimum && _maxDraft == value) _maxDraft = null;
    });
  }
}

class _GraphLimitEditor extends StatelessWidget {
  final int currentValue;
  final ValueChanged<int> onValueChanged;
  final VoidCallback onSave;
  final bool isMinValue;
  // Generate values from 400 to 5000 in steps of 100
  static final List<int> _maxValues = List.generate(
    47, // (5000 - 400) / 100 + 1
    (index) => 400 + (index * 100),
  );

  // Generate values from 0 to 1600 in steps of 100
  static final List<int> _minValues = List.generate(
    17, // (1600 - 0) / 100 + 1
    (index) => index * 100,
  );

  const _GraphLimitEditor({
    required this.onSave,
    required this.currentValue,
    required this.onValueChanged,
    required this.isMinValue,
  });

  @override
  Widget build(BuildContext context) {
    final values = isMinValue ? _minValues : _maxValues;
    return Row(children: [
      Expanded(
          child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isMinValue ? 'Graph Min Value' : 'Graph Max Value',
            style: context.textTheme.bodyMedium?.weight600,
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
                    DropdownMenuItem(
                        value: currentValue,
                        enabled: false,
                        child: Text('$currentValue ppm')),
                  for (final value in values)
                    DropdownMenuItem(value: value, child: Text('$value ppm')),
                ],
                onChanged: (int? newValue) {
                  if (newValue != null) {
                    onValueChanged(newValue);
                  }
                },
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Select a value between ${values.first} and ${values.last} ppm',
            style: context.textTheme.bodySmall?.copyWith(
              color: Colors.grey.shade600,
            ),
          ),
        ],
      )),
      const SizedBox(width: 12),
      Button(wrapWidth: true, onPressed: onSave, child: const Text('Set')),
    ]);
  }
}
