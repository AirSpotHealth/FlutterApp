import 'package:material_ui/material_ui.dart';

class FirmwareVersionRow extends StatelessWidget {
  const FirmwareVersionRow(
      {super.key, required this.label, required this.value, this.action});
  final String label;
  final Widget value;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
            color: Colors.grey.shade200,
            borderRadius: BorderRadius.circular(8)),
        child: Row(children: [
          Text(label),
          const Spacer(),
          value,
          if (action != null) ...[const SizedBox(width: 16), action!],
        ]),
      );
}
