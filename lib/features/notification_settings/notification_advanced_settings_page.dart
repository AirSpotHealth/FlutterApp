import 'widgets/advanced_notification_sections.dart';
import 'package:airspothealth/core/models/notification_preferences.dart';
import 'package:airspothealth/core/providers/notification_preferences_provider.dart';
import 'package:airspothealth/core/utils/extensions.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Thresholds, timing and quiet hours for smart notifications.
class NotificationAdvancedSettingsPage extends ConsumerWidget {
  const NotificationAdvancedSettingsPage({required this.deviceId, super.key});

  final String deviceId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text('Advanced settings', style: TextStyle(fontSize: 18)),
        actions: [
          IconButton(
            icon: const Icon(Icons.restore),
            tooltip: 'Reset thresholds and timing',
            onPressed: () => _reset(context, ref),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        children: [
          NotificationThresholdSection(deviceId: deviceId),
          NotificationTimingSection(deviceId: deviceId),
          NotificationQuietHoursSection(deviceId: deviceId),
        ],
      ),
    );
  }

  Future<void> _reset(BuildContext context, WidgetRef ref) async {
    final notifier =
        ref.read(notificationPreferencesProvider(deviceId).notifier);
    await notifier.setThresholds(
      stuffy: NotificationPreferences.defaultStuffyThreshold,
      better: NotificationPreferences.defaultBetterThreshold,
      poor: NotificationPreferences.defaultPoorThreshold,
    );
    await notifier.setTiming(
      stuffyPersistMinutes: NotificationPreferences.defaultStuffyPersistMinutes,
      betterPersistMinutes: NotificationPreferences.defaultBetterPersistMinutes,
      poorPersistMinutes: NotificationPreferences.defaultPoorPersistMinutes,
      reminderMinutes: NotificationPreferences.defaultReminderMinutes,
      highPriorityReminderMinutes:
          NotificationPreferences.defaultHighPriorityReminderMinutes,
      recoveryMinutes: NotificationPreferences.defaultRecoveryMinutes,
    );
    await notifier.setQuietHours(enabled: false);
    if (context.mounted) {
      context.showSnackBar('Advanced settings reset to defaults');
    }
  }
}
