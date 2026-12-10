import 'package:material_ui/material_ui.dart';

/// Identifies a Slim in both the scan results and the saved device list.
class SlimDeviceBadge extends StatelessWidget {
  const SlimDeviceBadge({super.key});
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(
          color: const Color(0xFFFFF3E0),
          borderRadius: BorderRadius.circular(4),
          border: Border.all(color: const Color(0xFFFE9A23), width: 0.8),
        ),
        child: const Text(
          'Slim',
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w600,
            color: Color(0xFFFE9A23),
          ),
        ),
      );
}
