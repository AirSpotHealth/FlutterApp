import 'package:airspothealth/core/widgets/settings_time_picker.dart';
import 'package:material_ui/material_ui.dart';

class DeviceTimeTile extends StatelessWidget {
  const DeviceTimeTile({
    super.key,
    required this.title,
    required this.pickerTitle,
    required this.time,
    this.defaultHour = 0,
    required this.onSelected,
    this.padding = const EdgeInsets.symmetric(horizontal: 16),
    this.leading,
  });

  final String title;
  final String pickerTitle;
  final DateTime? time;
  final int defaultHour;
  final ValueChanged<DateTime> onSelected;
  final EdgeInsets padding;
  final Widget? leading;

  @override
  Widget build(BuildContext context) => ListTile(
        contentPadding: padding,
        leading: leading,
        title: Text(title,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
        subtitle: Text(settingsTimeLabel(time),
            style: const TextStyle(fontSize: 14, color: Colors.grey)),
        onTap: () => showSettingsTimePicker(context,
            title: pickerTitle,
            initialTime: time == null
                ? TimeOfDay(hour: defaultHour, minute: 0)
                : TimeOfDay.fromDateTime(time!),
            onSelected: onSelected),
      );
}
