import 'package:airspothealth/core/utils/extensions.dart';
import 'package:airspothealth/core/utils/local_date_format.dart';
import 'package:airspothealth/core/theme/app_colors.dart';
import 'package:bottom_picker/bottom_picker.dart';
import 'package:material_ui/material_ui.dart';

/// The clock format used by manual time, device DND, and notification quiet hours.
String settingsTimeLabel(DateTime? time) {
  if (time == null) return 'Not set';
  if (_uses12HourClock) return time.format12Hour();
  return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
}

bool get _uses12HourClock =>
    LocalDateFormat.instance.systemTimeFormat.pattern!.contains('a');

void showSettingsTimePicker(
  BuildContext context, {
  required String title,
  required TimeOfDay initialTime,
  required ValueChanged<DateTime> onSelected,
}) {
  BottomPicker.time(
    headerBuilder: (_) => Text(title,
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
    initialTime: Time(hours: initialTime.hour, minutes: initialTime.minute),
    dismissable: true,
    use24hFormat: !_uses12HourClock,
    buttonBuilder: (picker, _) => _TimePickerSubmitButton(
      picker: picker,
      onTimeSelected: (picked) => onSelected(
          DateTime.now().copyWith(hour: picked.hour, minute: picked.minute)),
    ),
  ).show(context);
}

class _TimePickerSubmitButton extends StatelessWidget {
  const _TimePickerSubmitButton({
    required this.picker,
    required this.onTimeSelected,
  });

  final BottomPicker picker;
  final ValueChanged<DateTime> onTimeSelected;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: Align(
        child: SizedBox(
          width: MediaQuery.sizeOf(context).width * 0.8,
          child: FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.brandColorGreen,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            onPressed: () {
              final time = picker.currentValue;
              if (time is! DateTime) return;
              onTimeSelected(time);
              picker.dismiss();
            },
            child: const Text('Select'),
          ),
        ),
      ),
    );
  }
}
