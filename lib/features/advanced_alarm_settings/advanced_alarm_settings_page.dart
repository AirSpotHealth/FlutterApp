import 'package:airspothealth/core/providers/device_settings_provider.dart';
import 'package:airspothealth/core/utils/extensions.dart';
import 'package:airspothealth/core/widgets/button.dart';
import 'package:airspothealth/features/advanced_alarm_settings/providers/advanced_alarm_settings_provider.dart';
import 'package:airspothealth/features/advanced_alarm_settings/widgets/alarm_level_row.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AdvancedAlarmSettingsPage extends ConsumerWidget {
  const AdvancedAlarmSettingsPage({super.key, required this.deviceId});
  final String deviceId;

  Future<void> _submit(BuildContext context, Future<void> Function() action,
      {String? success, required String failure}) async {
    try {
      await action();
      if (context.mounted && success != null) context.showSnackBar(success);
    } catch (_) {
      if (context.mounted) context.showSnackBar(failure);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final editor = advancedAlarmSettingsProvider(deviceId);
    final (count, hasUnsavedChanges, busy) =
        ref.watch(editor.select((s) => (s.levels.length, s.hasEdits, s.busy)));
    final (illuminate, alarmOnFall) = ref.watch(deviceSettingsProvider(deviceId)
        .select((s) => (s.screenOnAlarm, s.alarmOnCo2Fall)));
    final actions = ref.read(editor.notifier);

    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text('Advanced Alarm Settings',
            style: TextStyle(fontSize: 18)),
        actions: [
          IconButton(
            icon: const Icon(Icons.restore),
            tooltip: 'Reset to Defaults',
            onPressed: busy
                ? null
                : () => _submit(context, actions.resetToDefaults,
                    success: 'All advanced settings reset to defaults',
                    failure:
                        'Could not reset alarm settings. Reconnect and try again.'),
          )
        ],
      ),
      body: Stack(
        children: [
          ListView(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 70),
            children: [
              _buildSwitch(
                  'Screen Illumination',
                  'Turn on screen when alarm triggers',
                  illuminate,
                  busy
                      ? null
                      : (value) => _submit(
                          context, () => actions.setScreenOnAlarm(value),
                          failure:
                              'Could not change screen illumination. Please try again.')),
              const SizedBox(height: 10),
              _buildSwitch(
                  'Alarm on CO₂ Fall',
                  'Trigger alarm on CO₂ fall',
                  alarmOnFall,
                  busy
                      ? null
                      : (value) => _submit(
                          context, () => actions.setAlarmOnCo2Fall(value),
                          failure:
                              'Could not change the CO₂ fall alarm. Please try again.')),
              const SizedBox(height: 10),
              _buildAlarmLevelsSection(context, count, busy),
            ],
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              transitionBuilder: (Widget child, Animation<double> animation) {
                final offsetAnimation = Tween<Offset>(
                  begin: const Offset(0.0, 0.5), // Start slightly below
                  end: Offset.zero,
                ).animate(CurvedAnimation(
                  parent: animation,
                  curve: Curves.easeInOut,
                ));
                final fadeAnimation = CurvedAnimation(
                  parent: animation,
                  curve: Curves.easeInOut,
                );
                return SlideTransition(
                  position: offsetAnimation,
                  child: FadeTransition(
                    opacity: fadeAnimation,
                    child: child,
                  ),
                );
              },
              child: hasUnsavedChanges
                  ? Padding(
                      key: const ValueKey('saveButton'),
                      padding: const EdgeInsets.all(16.0),
                      child: Button(
                        label: 'Save changes',
                        prefixIcon: const Icon(Icons.save, color: Colors.white),
                        backgroundColor: context.theme.primaryColor,
                        disabled: busy,
                        onPressed: () => _submit(context, actions.saveLevels,
                            success: 'Alarm level changes saved',
                            failure:
                                'Could not save all alarm levels. Please try again.'),
                      ),
                    )
                  : const SizedBox.shrink(key: ValueKey('emptySpace')),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSwitch(String title, String subtitle, bool enabled,
      ValueChanged<bool>? onChanged) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 6,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 0),
        title: Text(title,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
        subtitle: Text(subtitle,
            style: const TextStyle(fontSize: 11, color: Colors.grey)),
        trailing: Switch(
          value: enabled,
          onChanged: onChanged,
          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
      ),
    );
  }

  Widget _buildAlarmLevelsSection(BuildContext context, int count, bool busy) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 6),
          child: Row(
            children: [
              const Icon(Icons.notifications_active_outlined,
                  size: 18, color: Colors.grey),
              const SizedBox(width: 6),
              Text('Alarm Levels',
                  style: context.textTheme.bodyMedium
                      ?.copyWith(fontWeight: FontWeight.w600, fontSize: 14)),
            ],
          ),
        ),
        const SizedBox(height: 6),
        Text(
          "Set beeps/vibrations and CO₂ levels for alarms.", // More concise text
          style: context.textTheme.bodySmall?.copyWith(
            color: Colors.grey,
            fontSize: 11,
          ),
        ),
        const SizedBox(height: 10),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: .05),
                blurRadius: 6,
                offset: const Offset(0, 1),
              ),
            ],
          ),
          child: Column(
            children: [
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12.0, vertical: 6.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                        flex: 2,
                        child: Text('CO₂ (ppm)',
                            style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                                color: Colors.grey.shade700))),
                    Expanded(
                        child: Text('Repeats',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                                color: Colors.grey.shade700))),
                    Expanded(
                        child: Text('Enabled',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                                color: Colors.grey.shade700))),
                  ],
                ),
              ),
              const Divider(height: 1, indent: 12, endIndent: 12),
              ListView.separated(
                shrinkWrap: true,
                itemCount: count,
                physics: const ClampingScrollPhysics(),
                separatorBuilder: (context, index) {
                  return const Divider(height: 1, indent: 12, endIndent: 12);
                },
                itemBuilder: (context, index) {
                  return AlarmLevelRow(
                    busy: busy,
                    index: index,
                    deviceId: deviceId,
                  );
                },
              ),
            ],
          ),
        ),
      ],
    );
  }
}
