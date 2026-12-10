import 'package:airspothealth/core/theme/app_colors.dart';
import 'package:airspothealth/core/widgets/app_bottomsheet.dart';
import 'package:material_ui/material_ui.dart';

Future<T?> showVentilationSheet<T>(BuildContext context, Widget child) =>
    showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => AppBottomSheet(child: child),
    );

class VentilationSheetContent extends StatelessWidget {
  const VentilationSheetContent({
    super.key,
    required this.title,
    required this.intro,
    required this.children,
    required this.actionLabel,
    required this.onAction,
  });

  final String title;
  final String intro;
  final List<Widget> children;
  final String actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: theme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text(intro,
              style: theme.bodySmall?.copyWith(color: AppColors.textSecondary)),
          const SizedBox(height: 8),
          ...children,
          SizedBox(
            width: double.infinity,
            height: 48,
            child: FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primaryColor,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: onAction,
              child: Text(actionLabel,
                  style: const TextStyle(fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    );
  }
}
