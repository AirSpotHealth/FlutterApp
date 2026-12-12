import 'package:airspothealth/core/utils/extensions.dart';
import 'package:airspothealth/core/widgets/custom_bottom_picker.dart';
import 'package:airspothealth/features/advanced_alarm_settings/providers/advanced_alarm_settings_provider.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AlarmLevelRow extends ConsumerWidget {
  const AlarmLevelRow(
      {super.key,
      required this.deviceId,
      required this.index,
      required this.busy});

  final int index;
  final String deviceId;
  final bool busy;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = advancedAlarmSettingsProvider(deviceId);
    final currentAlarm =
        ref.watch(provider.select((s) => s.levels.elementAtOrNull(index)));
    if (currentAlarm == null) return const SizedBox.shrink();

    void pick(
        {required String title,
        required int min,
        required int max,
        required int step,
        required int initial,
        String? suffix,
        required ValueChanged<int> submit}) {
      CustomBottomPicker.showNumeric(
        context: context,
        min: min,
        max: max,
        step: step,
        initialValue: initial,
        title: title,
        suffix: suffix,
        submitButtonText: 'Done',
        selectedTextColor: context.theme.primaryColor,
        onSubmit: (value) {
          if (context.mounted && value > 0) submit(value);
        },
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: InkWell(
              onTap: busy
                  ? null
                  : () => pick(
                      title: 'Select CO₂ Level',
                      min: 100,
                      max: 5000,
                      step: 100,
                      initial: currentAlarm.co2Threshold,
                      suffix: 'ppm',
                      submit: (value) => ref
                          .read(provider.notifier)
                          .editLevel(index, co2Threshold: value)),
              borderRadius: BorderRadius.circular(6),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey[200]!),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${currentAlarm.co2Threshold}',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'ppm',
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            flex: 1,
            child: InkWell(
              onTap: busy
                  ? null
                  : () => pick(
                      title: 'Select Alarm Repeats',
                      min: 1,
                      max: 10,
                      step: 1,
                      initial: currentAlarm.repeatCount,
                      submit: (value) => ref
                          .read(provider.notifier)
                          .editLevel(index, repeatCount: value)),
              borderRadius: BorderRadius.circular(6),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey[200]!),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  '${currentAlarm.repeatCount}',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ),
          Expanded(
            flex: 1,
            child: Switch(
              value: currentAlarm.enabled,
              onChanged: busy
                  ? null
                  : (value) => ref
                      .read(provider.notifier)
                      .editLevel(index, enabled: value),
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
          ),
        ],
      ),
    );
  }
}
