import 'package:airspothealth/core/models/ventilation_level.dart';
import 'package:airspothealth/core/services/ventilation_notification_coordinator.dart';
import 'package:airspothealth/core/theme/app_colors.dart';
import 'package:airspothealth/core/utils/extensions.dart';
import 'package:airspothealth/features/notification_settings/widgets/ventilation_sheet.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// "What did you do?" single-choice sheet shown after "I've taken action".
Future<void> showTakenActionSheet(BuildContext context,
    {required String deviceId}) {
  return showVentilationSheet<void>(
      context, TakenActionSheet(deviceId: deviceId));
}

class TakenActionSheet extends ConsumerStatefulWidget {
  const TakenActionSheet({required this.deviceId, super.key});

  final String deviceId;

  @override
  ConsumerState<TakenActionSheet> createState() => _TakenActionSheetState();
}

class _TakenActionSheetState extends ConsumerState<TakenActionSheet> {
  VentilationUserAction? _selected;
  bool _saving = false;

  @override
  Widget build(BuildContext context) {
    return VentilationSheetContent(
      title: VentilationCopy.takenActionTitle,
      intro: VentilationCopy.takenActionIntro,
      actionLabel: VentilationActionIds.doneLabel,
      onAction: _selected == null || _saving ? null : _recordAction,
      children: [
        RadioGroup<VentilationUserAction>(
          groupValue: _selected,
          onChanged: (v) {
            if (!_saving) setState(() => _selected = v);
          },
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final action in VentilationUserActionX.choices)
                RadioListTile<VentilationUserAction>(
                  value: action,
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.trailing,
                  secondary: Icon(action.icon, color: AppColors.textSecondary),
                  title: Text(action.label),
                ),
            ],
          ),
        ),
        const SizedBox(height: 8),
      ],
    );
  }

  Future<void> _recordAction() async {
    final action = _selected;
    if (action == null || _saving) return;
    final route = ModalRoute.of(context);
    setState(() => _saving = true);
    try {
      await ref
          .read(ventilationCoordinatorProvider)
          .recordUserAction(widget.deviceId, action);
      if (mounted && route?.isCurrent == true) Navigator.of(context).pop();
    } catch (_) {
      if (mounted && route?.isCurrent == true) {
        context.showSnackBar('Could not save your action. Please try again.');
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }
}
