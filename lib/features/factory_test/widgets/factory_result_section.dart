import 'package:airspothealth/core/utils/extensions.dart';
import 'package:material_ui/material_ui.dart';

class FactoryResultSection extends StatelessWidget {
  const FactoryResultSection(
      {required this.title,
      required this.children,
      this.action,
      this.spacing = 16,
      super.key});
  final String title;
  final List<Widget> children;
  final Widget? action;
  final double spacing;

  @override
  Widget build(BuildContext context) {
    final heading = Text(title,
        style: context.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600, color: Colors.grey.shade800));
    return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 6,
              offset: const Offset(0, 1),
            ),
          ],
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          if (action == null)
            heading
          else
            Row(children: [Expanded(child: heading), action!]),
          SizedBox(height: spacing),
          ...children,
        ]));
  }
}
