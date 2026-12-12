import 'package:airspothealth/core/utils/extensions.dart';
import 'package:material_ui/material_ui.dart';

class SettingsSwitchTile extends StatelessWidget {
  const SettingsSwitchTile(
      {required this.title,
      required this.subtitle,
      required this.value,
      required this.onChanged,
      this.icon,
      super.key});
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool>? onChanged;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      elevation: 1,
      shadowColor: Colors.black.withValues(alpha: 0.15),
      borderRadius: BorderRadius.circular(8),
      clipBehavior: Clip.antiAlias,
      child: SwitchListTile(
        value: value,
        onChanged: onChanged,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12),
        secondary: icon == null
            ? null
            : Icon(
                icon,
                size: 20,
                color: value ? context.theme.primaryColor : Colors.grey,
              ),
        title: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title,
                style:
                    const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
            Text(subtitle,
                style: const TextStyle(fontSize: 11, color: Colors.grey)),
          ],
        ),
      ),
    );
  }
}
