import 'package:airspothealth/core/models/device_settings.dart';
import 'package:airspothealth/core/providers/device_settings_provider.dart';
import 'package:airspothealth/core/utils/local_date_format.dart';
import 'package:airspothealth/features/add_device/providers/ble_device_connection_provider.dart';
import 'package:airspothealth/features/device_graph/providers/ble_device_provider.dart';
import 'package:airspothealth/features/device_settings/models/setting_item.dart';
import 'package:airspothealth/features/device_settings/pages/dnd_settings_page.dart';
import 'package:airspothealth/features/device_settings/widgets/connected_setting_link.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class _DndSettings extends DeviceSettingsNotifier {
  final edits = <({DateTime? start, DateTime? end})>[];

  @override
  DeviceSettings build(String arg) =>
      DeviceSettings(deviceId: arg, dndEnabled: true);

  @override
  Future<void> setDnd({bool? enabled, DateTime? start, DateTime? end}) async {
    edits.add((start: start, end: end));
    state = state.copyWith(
        dndStartTime: start, dndEndTime: end, dndEnabled: enabled);
  }
}

void main() {
  setUpAll(LocalDateFormat.instance.initialize);

  testWidgets(
      'DND pickers preserve their defaults and only submit the edited endpoint',
      (tester) async {
    const id = 'bedroom';
    final container = ProviderContainer(overrides: [
      savedDeviceProvider(id).overrideWithValue(null),
      deviceSettingsProvider(id).overrideWith(_DndSettings.new),
    ]);
    addTearDown(container.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: DndSettingsPage(deviceId: id))));
    final settings =
        container.read(deviceSettingsProvider(id).notifier) as _DndSettings;
    await tester.tap(find.text('Start time'));
    await tester.pumpAndSettle();
    expect(find.text('Select start time'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(settings.edits, isEmpty);
    for (final label in ['Start time', 'End time']) {
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Select'));
      await tester.pumpAndSettle();
    }
    expect(settings.edits.map((e) => (e.start?.hour, e.end?.hour)),
        [(22, null), (null, 6)]);
    expect(settings.edits.first.start?.minute, 0);
    expect(settings.edits.last.end?.minute, 0);
  });

  for (final connected in [false, true]) {
    testWidgets(
        'device setting link uses the connection at tap, connected=$connected',
        (tester) async {
      const id = 'office';
      var bonded = false;
      final container = ProviderContainer(overrides: [
        bleDeviceConnectionProvider(id).overrideWithBuild((ref, _) =>
            bonded ? BluetoothBondState.bonded : BluetoothBondState.none),
      ]);
      addTearDown(container.dispose);
      final router = GoRouter(routes: [
        GoRoute(
            path: '/',
            builder: (context, _) => Scaffold(
                body: TextButton(
                    onPressed: () => context.push('/settings'),
                    child: const Text('Device')))),
        GoRoute(
            path: '/settings',
            builder: (_, __) => Scaffold(
                body: ConnectedSettingLink(
                    deviceId: id,
                    item: SettingItem(
                        title: 'Clock',
                        leadingWidget: const Icon(Icons.schedule),
                        route: 'clock')))),
        GoRoute(
            name: 'clock',
            path: '/clock/:deviceId',
            builder: (_, state) => Scaffold(
                body: Text('Clock for ${state.pathParameters['deviceId']}'))),
      ]);
      addTearDown(router.dispose);
      await tester.pumpWidget(UncontrolledProviderScope(
          container: container,
          child: MaterialApp.router(routerConfig: router)));
      await tester.tap(find.text('Device'));
      await tester.pumpAndSettle();
      bonded = connected;
      container.invalidate(bleDeviceConnectionProvider(id));
      await tester.tap(find.text('Clock'));
      await tester.pumpAndSettle();
      expect(
          find.text(connected ? 'Clock for office' : 'Device'), findsOneWidget);
      if (!connected) expect(find.text('Device not connected'), findsOneWidget);
    });
  }
}
