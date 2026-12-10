import 'dart:async';

import 'package:airspothealth/core/models/device_settings.dart';
import 'package:airspothealth/core/models/notification_preferences.dart';
import 'package:airspothealth/core/models/ventilation_level.dart';
import 'package:airspothealth/core/providers/device_settings_provider.dart';
import 'package:airspothealth/core/providers/notification_preferences_provider.dart';
import 'package:airspothealth/core/services/ventilation_notification_coordinator.dart';
import 'package:airspothealth/core/utils/local_date_format.dart';
import 'package:airspothealth/features/notification_settings/notification_advanced_settings_page.dart';
import 'package:airspothealth/features/app_setup/providers/dev_mode_provider.dart';
import 'package:airspothealth/features/notification_settings/notification_settings_page.dart';
import 'package:airspothealth/features/notification_settings/widgets/guidance_sheet.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

class _Coordinator extends Fake implements VentilationNotificationCoordinator {
  final recorded = <(String, VentilationUserAction)>[];
  final done = Completer<void>();

  @override
  Future<void> recordUserAction(String deviceId, VentilationUserAction action) {
    recorded.add((deviceId, action));
    return done.future;
  }
}

class _InMemoryPreferences extends NotificationPreferencesNotifier {
  @override
  NotificationPreferences build(String deviceId) =>
      NotificationPreferences(deviceId: deviceId);

  @override
  Future<void> updatePreferences(
          NotificationPreferences Function(NotificationPreferences) update,
          {bool persist = true}) =>
      super.updatePreferences(update, persist: false);
}

void main() {
  setUpAll(LocalDateFormat.instance.initialize);
  testWidgets(
      'notification history appears once with smart notifications on or off',
      (tester) async {
    const id = 'kitchen';
    final prefs = notificationPreferencesProvider(id);
    final container = ProviderContainer(overrides: [
      devModeProvider.overrideWithBuild((_, __) => false),
      deviceSettingsProvider(id)
          .overrideWithBuild((_, __) => DeviceSettings(deviceId: id)),
      prefs.overrideWithBuild((_, __) => NotificationPreferences(deviceId: id)),
    ]);
    addTearDown(container.dispose);
    addTearDown(tester.view.resetPhysicalSize);
    tester.view.physicalSize = const Size(1000, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(UncontrolledProviderScope(
        container: container,
        child:
            const MaterialApp(home: NotificationSettingsPage(deviceId: id))));
    expect(find.text('Notification history'), findsOneWidget);
    expect(find.text('Advanced settings'), findsNothing);
    await container.read(prefs.notifier).updatePreferences(
        (p) => p.copyWith(smartNotificationsEnabled: true),
        persist: false);
    await tester.pumpAndSettle();
    expect(find.text('More control'), findsOneWidget);
    expect(find.text('Notification history'), findsOneWidget);
    expect(find.text('Advanced settings'), findsOneWidget);
  });

  testWidgets(
      'advanced settings preserve separate timing and quiet-hour controls',
      (tester) async {
    const id = 'desk';
    final prefs = notificationPreferencesProvider(id);
    final container = ProviderContainer(
        overrides: [prefs.overrideWith(_InMemoryPreferences.new)]);
    addTearDown(container.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(
            home: NotificationAdvancedSettingsPage(deviceId: id))));
    final list = find.byType(Scrollable).first;
    final reminders = find.text('Reminder interval for poor ventilation');
    await tester.scrollUntilVisible(reminders.hitTestable(), 140,
        scrollable: list);
    await tester.pumpAndSettle();
    await tester.tap(reminders);
    await tester.pumpAndSettle();
    expect(find.text('Confirm'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    final toggle = find.widgetWithText(SwitchListTile, 'Quiet hours');
    await tester.scrollUntilVisible(toggle.hitTestable(), 140,
        scrollable: list);
    await tester.pumpAndSettle();
    await tester.tap(toggle);
    await tester.pumpAndSettle();
    final saved = container.read(prefs);
    expect(saved.quietHoursStart!.hour, 22);
    expect(saved.quietHoursEnd!.hour, 6);
    final start = find.text('Start time');
    await tester.ensureVisible(start);
    await tester.pumpAndSettle();
    await tester.tap(start);
    await tester.pumpAndSettle();
    expect(find.text('Select start time'), findsOneWidget);
    await tester.tap(find.text('Select'));
    await tester.pumpAndSettle();
    expect(container.read(prefs).quietHoursEnd, saved.quietHoursEnd);
    await tester.tap(find.byTooltip('Reset thresholds and timing'));
    await tester.pumpAndSettle();
    expect(container.read(prefs).quietHoursEnabled, isFalse);
    expect(find.text('Start time'), findsNothing);
  });

  testWidgets(
      'guidance opens the action sheet once and records only the chosen device and action',
      (tester) async {
    tester.view.physicalSize = const Size(375, 440);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final coordinator = _Coordinator();
    await tester.pumpWidget(ProviderScope(
        overrides: [
          ventilationCoordinatorProvider.overrideWithValue(coordinator)
        ],
        child: MaterialApp(
            home: Scaffold(
                body: Builder(
                    builder: (context) => TextButton(
                        onPressed: () =>
                            showGuidanceSheet(context, deviceId: 'study'),
                        child: const Text('Guidance')))))));
    await tester.tap(find.text('Guidance'));
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text(VentilationCopy.takenActionTitle), findsNothing);
    await tester.tap(find.text('Guidance'));
    await tester.pumpAndSettle();
    final next = find.text(VentilationActionIds.takenActionLabel);
    await tester.ensureVisible(next);
    await tester.tap(next);
    await tester.pumpAndSettle();
    expect(find.text(VentilationCopy.takenActionTitle), findsOneWidget);
    final done =
        find.widgetWithText(FilledButton, VentilationActionIds.doneLabel);
    expect(tester.widget<FilledButton>(done).onPressed, isNull);
    const action = VentilationUserAction.openedWindowOrDoor;
    await tester.tap(find.text(action.label));
    await tester.pump();
    await tester.ensureVisible(done);
    await tester.tap(done);
    await tester.tap(done);
    await tester.pump();
    expect(coordinator.recorded, [('study', action)]);
    coordinator.done.complete();
    await tester.pumpAndSettle();
    expect(find.text('Guidance'), findsOneWidget);
    expect(find.text(VentilationCopy.takenActionTitle), findsNothing);
  });
}
