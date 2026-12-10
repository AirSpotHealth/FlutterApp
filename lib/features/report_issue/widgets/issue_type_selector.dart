import 'report_form_controls.dart';
import 'package:airspothealth/features/report_issue/models/issue_report.dart';
import 'package:material_ui/material_ui.dart';

/// Dropdown selector for choosing an issue type.
class IssueTypeSelector extends StatelessWidget {
  const IssueTypeSelector({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final IssueType? value;
  final ValueChanged<IssueType?> onChanged;

  @override
  Widget build(BuildContext context) {
    Widget option(IssueType type, {required bool selected}) {
      final color = type == IssueType.device ? Colors.blue : Colors.green;
      final icon = Icon(
          type == IssueType.device ? Icons.bluetooth : Icons.phone_android,
          size: 18,
          color: color.shade600);
      return Row(
          mainAxisSize: selected ? MainAxisSize.min : MainAxisSize.max,
          children: [
            if (selected)
              icon
            else
              Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                      color: color.shade50,
                      borderRadius: BorderRadius.circular(8)),
                  child: icon),
            SizedBox(width: selected ? 8 : 12),
            Text(type.displayName),
          ]);
    }

    return ReportDropdown<IssueType>(
      value: value,
      hint: 'Select issue type',
      onChanged: onChanged,
      items: [
        for (final type in IssueType.values)
          DropdownMenuItem(value: type, child: option(type, selected: false))
      ],
      selectedItemBuilder: (_) => [
        for (final type in IssueType.values)
          Align(
              alignment: Alignment.centerLeft,
              child: option(type, selected: true))
      ],
    );
  }
}
