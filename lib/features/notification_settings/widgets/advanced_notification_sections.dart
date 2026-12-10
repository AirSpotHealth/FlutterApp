import 'package:airspothealth/core/models/ventilation_level.dart';
import 'package:airspothealth/core/providers/notification_preferences_provider.dart';
import 'package:airspothealth/core/theme/app_colors.dart';
import 'package:airspothealth/core/utils/extensions.dart';
import 'package:airspothealth/core/widgets/custom_bottom_picker.dart';
import 'package:airspothealth/core/widgets/settings_time_picker.dart';
import 'package:airspothealth/features/notification_settings/widgets/notification_settings_widgets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class NotificationThresholdSection extends ConsumerWidget {
  const NotificationThresholdSection({required this.deviceId, super.key});
  final String deviceId;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = notificationPreferencesProvider(deviceId);
    final (stuffyThreshold, betterThreshold, poorThreshold) = ref.watch(
        provider.select(
            (s) => (s.stuffyThreshold, s.betterThreshold, s.poorThreshold)));
    final notifier = ref.read(provider.notifier);
    return SettingsSection(
        title: 'Thresholds',
        description:
            'Each state must stay above its threshold for the time below before AirSpot notifies you. Levels must increase from stuffy to poor.',
        children: [
          _thresholdRow(
            context,
            level: VentilationLevel.stuffy,
            title: 'Air is getting stuffy',
            value: stuffyThreshold,
            onPick: (v) {
              if (v >= betterThreshold) {
                context.showSnackBar(
                    'Must be below the ${VentilationCopy.ppm(betterThreshold)} ppm level');
                return;
              }
              notifier.setThresholds(stuffy: v);
            },
          ),
          _thresholdRow(
            context,
            level: VentilationLevel.better,
            title: 'Ventilation could be better',
            value: betterThreshold,
            onPick: (v) {
              if (v <= stuffyThreshold || v >= poorThreshold) {
                context
                    .showSnackBar('Must be between the stuffy and poor levels');
                return;
              }
              notifier.setThresholds(better: v);
            },
          ),
          _thresholdRow(
            context,
            level: VentilationLevel.poor,
            title: 'Poor ventilation',
            value: poorThreshold,
            onPick: (v) {
              if (v <= betterThreshold) {
                context.showSnackBar(
                    'Must be above the ${VentilationCopy.ppm(betterThreshold)} ppm level');
                return;
              }
              notifier.setThresholds(poor: v);
            },
          ),
        ]);
  }

  Widget _thresholdRow(
    BuildContext context, {
    required VentilationLevel level,
    required String title,
    required int value,
    required ValueChanged<int> onPick,
  }) {
    return SettingsValueRow(
      title: title,
      value: '${VentilationCopy.ppm(value)} ppm',
      leading: Icon(level.icon, color: level.color),
      onTap: () => CustomBottomPicker.showNumeric(
        context: context,
        min: 400,
        max: 3000,
        step: 50,
        initialValue: value,
        title: title,
        suffix: 'ppm',
        onSubmit: onPick,
      ),
    );
  }
}

class NotificationTimingSection extends ConsumerWidget {
  const NotificationTimingSection({required this.deviceId, super.key});
  final String deviceId;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = notificationPreferencesProvider(deviceId);
    final (
      stuffyPersistMinutes,
      betterPersistMinutes,
      poorPersistMinutes,
      reminderMinutes,
      highPriorityReminderMinutes,
      recoveryMinutes
    ) = ref.watch(provider.select((s) => (
          s.stuffyPersistMinutes,
          s.betterPersistMinutes,
          s.poorPersistMinutes,
          s.reminderMinutes,
          s.highPriorityReminderMinutes,
          s.recoveryMinutes
        )));
    final notifier = ref.read(provider.notifier);
    return SettingsSection(title: 'Timing', children: [
      _minutesRow(context,
          title: 'Stuffy air must persist for',
          value: stuffyPersistMinutes,
          onPick: (v) => notifier.setTiming(stuffyPersistMinutes: v)),
      _minutesRow(context,
          title: 'Ventilation could be better after',
          value: betterPersistMinutes,
          onPick: (v) => notifier.setTiming(betterPersistMinutes: v)),
      _minutesRow(context,
          title: 'Poor ventilation after',
          value: poorPersistMinutes,
          onPick: (v) => notifier.setTiming(poorPersistMinutes: v)),
      _minutesRow(context,
          title: 'Reminder interval',
          value: reminderMinutes,
          onPick: (v) => notifier.setTiming(reminderMinutes: v)),
      _minutesRow(context,
          title: 'Reminder interval for poor ventilation',
          value: highPriorityReminderMinutes,
          onPick: (v) => notifier.setTiming(highPriorityReminderMinutes: v)),
      _minutesRow(context,
          title: 'Air counts as improved after',
          subtitle: 'Time below the stuffy level',
          value: recoveryMinutes,
          max: 30,
          onPick: (v) => notifier.setTiming(recoveryMinutes: v)),
    ]);
  }

  Widget _minutesRow(
    BuildContext context, {
    required String title,
    String? subtitle,
    required int value,
    int max = 60,
    required ValueChanged<int> onPick,
  }) {
    return SettingsValueRow(
      title: title,
      subtitle: subtitle,
      value: '$value min',
      onTap: () => CustomBottomPicker.showNumeric(
        context: context,
        min: 1,
        max: max,
        initialValue: value,
        title: title,
        suffix: 'min',
        onSubmit: onPick,
      ),
    );
  }
}

class NotificationQuietHoursSection extends ConsumerWidget {
  const NotificationQuietHoursSection({required this.deviceId, super.key});
  final String deviceId;
  static const _defaultQuietStartHour = 22;
  static const _defaultQuietEndHour = 6;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = notificationPreferencesProvider(deviceId);
    final (quietHoursEnabled, quietHoursStart, quietHoursEnd) = ref.watch(
        provider.select(
            (s) => (s.quietHoursEnabled, s.quietHoursStart, s.quietHoursEnd)));
    final notifier = ref.read(provider.notifier);
    return SettingsSection(title: 'Quiet hours', children: [
      SettingsSwitchRow(
        title: 'Quiet hours',
        subtitle: 'Pause notifications during these hours',
        value: quietHoursEnabled,
        activeColor: AppColors.ventGreen,
        onChanged: (v) => notifier.setQuietHours(
          enabled: v,
          start: quietHoursStart ??
              DateTime.now().copyWith(hour: _defaultQuietStartHour, minute: 0),
          end: quietHoursEnd ??
              DateTime.now().copyWith(hour: _defaultQuietEndHour, minute: 0),
        ),
      ),
      if (quietHoursEnabled) ...[
        _QuietHourRow(
            title: 'Start time',
            time: quietHoursStart,
            defaultHour: _defaultQuietStartHour,
            onPick: (t) => notifier.setQuietHours(start: t)),
        _QuietHourRow(
            title: 'End time',
            time: quietHoursEnd,
            defaultHour: _defaultQuietEndHour,
            onPick: (t) => notifier.setQuietHours(end: t)),
      ],
    ]);
  }
}

class _QuietHourRow extends StatelessWidget {
  const _QuietHourRow(
      {required this.title,
      required this.time,
      required this.defaultHour,
      required this.onPick});

  final String title;
  final DateTime? time;
  final int defaultHour;
  final ValueChanged<DateTime> onPick;

  @override
  Widget build(BuildContext context) => SettingsValueRow(
        title: title,
        value: settingsTimeLabel(time),
        onTap: () => showSettingsTimePicker(context,
            title: 'Select ${title.toLowerCase()}',
            initialTime: TimeOfDay(
                hour: time?.hour ?? defaultHour, minute: time?.minute ?? 0),
            onSelected: onPick),
      );
}
