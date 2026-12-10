import 'package:airspothealth/core/models/ventilation_level.dart';
import 'package:airspothealth/core/theme/app_colors.dart';
import 'package:airspothealth/features/notification_settings/widgets/ventilation_sheet.dart';
import 'package:airspothealth/features/notification_settings/widgets/taken_action_sheet.dart';
import 'package:material_ui/material_ui.dart';

/// "Improve the air" guidance shown for "What can I do?".
Future<void> showGuidanceSheet(BuildContext context,
    {required String deviceId}) async {
  final navigator = Navigator.of(context);
  final recordAction =
      await showVentilationSheet<bool>(context, const _GuidanceSheet());
  if (recordAction == true && navigator.mounted) {
    await showTakenActionSheet(navigator.overlay!.context, deviceId: deviceId);
  }
}

class _GuidanceSheet extends StatelessWidget {
  const _GuidanceSheet();

  static const _icons = [
    Icons.north_east_rounded,
    Icons.waves_rounded,
    Icons.east_rounded,
    Icons.remove_rounded,
  ];

  @override
  Widget build(BuildContext context) {
    return VentilationSheetContent(
      title: VentilationCopy.guidanceTitle,
      intro: VentilationCopy.guidanceIntro,
      actionLabel: VentilationActionIds.takenActionLabel,
      onAction: () => Navigator.pop(context, true),
      children: [
        for (var i = 0; i < VentilationCopy.guidanceItems.length; i++)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(_icons[i], color: AppColors.textSecondary),
            title: Text(VentilationCopy.guidanceItems[i]),
          ),
        const SizedBox(height: 8),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.primaryColor.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            VentilationCopy.guidanceNote,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),
        const SizedBox(height: 16),
      ],
    );
  }
}
