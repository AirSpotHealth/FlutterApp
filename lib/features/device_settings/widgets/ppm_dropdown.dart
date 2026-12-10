import 'package:material_ui/material_ui.dart';
import 'package:airspothealth/core/utils/extensions.dart';

class PpmDropdown extends StatelessWidget {
  const PpmDropdown(
      {super.key,
      required this.value,
      required this.values,
      required this.onChanged});
  final int value;
  final List<int> values;
  final ValueChanged<int>? onChanged;

  @override
  Widget build(BuildContext context) {
    final change = onChanged;
    return Container(
      decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.shade300),
          borderRadius: BorderRadius.circular(8)),
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: DropdownButtonHideUnderline(
          child: DropdownButton<int>(
        value: value,
        isExpanded: true,
        icon: const Icon(Icons.arrow_drop_down),
        style: context.textTheme.bodyMedium,
        items: [
          if (!values.contains(value))
            DropdownMenuItem(
                value: value, enabled: false, child: Text('$value ppm')),
          for (final option in values)
            DropdownMenuItem(value: option, child: Text('$option ppm')),
        ],
        onChanged: change == null
            ? null
            : (option) {
                if (option != null) change(option);
              },
      )),
    );
  }
}
