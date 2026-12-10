import 'dart:async';
import 'dart:io';

import 'package:airspothealth/core/models/device_settings.dart';
import 'package:airspothealth/core/providers/ble_device_communication_provider.dart';
import 'package:airspothealth/core/providers/device_settings_provider.dart';
import 'package:airspothealth/core/providers/isar_service_provider.dart';
import 'package:airspothealth/features/device_settings/providers/co2_zone_settings_provider.dart';
import 'package:airspothealth/features/device_settings/widgets/co2_ppm_range_picker_widget.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:isar_plus/isar_plus.dart';
import 'package:material_ui/material_ui.dart';

import 'history_coverage_test.dart' show initializeHistoryTestDatabase;
import 'settings_test_helpers.dart';
import 'slim_test_helpers.dart' show frame;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(initializeHistoryTestDatabase);
  const id = 'zone-device';
  final editor = co2ZoneSettingsProvider(id);
  late Isar db;
  late Directory directory;
  late ProviderContainer container;
  late Co2ZoneSettings actions;
  late ProviderSubscription<Co2ZoneState> subscription;
  late List<List<int>> commands;
  late Future<bool> Function(List<int>) write;
  setUp(() {
    directory = Directory.systemTemp.createTempSync('zone-settings-');
    db = Isar.open(
        schemas: [DeviceSettingsSchema],
        directory: directory.path,
        inspector: false);
    db.write((isar) => isar.deviceSettings.put(DeviceSettings(deviceId: id)));
    commands = [];
    write = (_) async => true;
    container = ProviderContainer(overrides: [
      isarServiceProvider.overrideWithValue(SettingsTestStorage(db)),
      bleDeviceCommunicationProvider(id)
          .overrideWith(() => SettingsTestTransport((bytes) {
                commands.add(bytes);
                return write(bytes);
              })),
    ]);
    subscription = container.listen(editor, (_, next) {});
    actions = container.read(editor.notifier);
  });
  tearDown(() async {
    container.dispose();
    await Future<void>.delayed(Duration.zero);
    db.close();
    directory.deleteSync(recursive: true);
  });
  DeviceSettings stored() => db.deviceSettings.get(id)!;

  test(
      'a failed write preserves the draft and a retry writes the existing threshold frame once',
      () async {
    final sent = Completer<bool>();
    write = (_) => sent.future;
    actions.edit(greenUpperLimit: 850, yellowUpperLimit: 1250);
    final first = actions.save();
    await expectLater(actions.save(), throwsStateError);
    actions.edit(greenUpperLimit: 900);
    expect(stored().greenUpperLimit, 800);
    sent.complete(false);
    await expectLater(first, throwsStateError);
    expect(container.read(editor).draft.greenUpperLimit, 850);
    expect(stored().yellowUpperLimit, 1000);
    db.write(
        (isar) => isar.deviceSettings.put(stored().copyWith(flightMode: true)));
    write = (_) async => true;
    await actions.save();
    await actions.save();
    final expected = frame(0x07, [3, 0x52, 4, 0xe2]);
    expect(commands, [expected, expected]);
    expect(stored().flightMode, true);
    expect(stored().thresholds, container.read(editor).draft);
  });

  test(
      'settings updates refresh an untouched limit without discarding the edited one',
      () async {
    actions.edit(greenUpperLimit: 850);
    container.read(deviceSettingsProvider(id).notifier).updateSetting((s) =>
        s.copyWith(
            thresholds: const DeviceThresholds(
                greenUpperLimit: 900, yellowUpperLimit: 1200)));
    final edited = container.read(editor).draft;
    expect(edited.greenUpperLimit, 850);
    expect(edited.yellowUpperLimit, 1200);
    expect(commands, isEmpty);
    actions.edit(greenUpperLimit: 1200);
    await expectLater(actions.save(), throwsArgumentError);
    expect(commands, isEmpty);
  });

  test(
      'a save completes across navigation but invalidation on forget discards a late write',
      () async {
    final sent = Completer<bool>();
    write = (_) => sent.future;
    actions.edit(greenUpperLimit: 850);
    final saving = actions.save();
    subscription.close();
    await container.pump();
    sent.complete(true);
    await saving;
    expect(stored().greenUpperLimit, 850);
    subscription = container.listen(editor, (_, next) {});
    actions = container.read(editor.notifier);
    final lateWrite = Completer<bool>();
    write = (_) => lateWrite.future;
    actions.edit(greenUpperLimit: 900);
    final abandoned = actions.save();
    container.invalidate(editor);
    await container.pump();
    db.write((isar) => isar.deviceSettings.delete(id));
    lateWrite.complete(true);
    await expectLater(abandoned, throwsStateError);
    expect(db.deviceSettings.get(id), isNull);
  });

  testWidgets(
      'a stored limit between picker increments is displayed and preserved',
      (tester) async {
    container.read(deviceSettingsProvider(id).notifier).updateSetting((s) =>
        s.copyWith(
            thresholds: const DeviceThresholds(
                greenUpperLimit: 825, yellowUpperLimit: 1100)));
    await tester.pumpWidget(UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(
            home: Scaffold(body: Co2PpmRangePickerWidget(deviceId: id)))));
    expect(find.text('825 ppm'), findsOneWidget);
    final picker = tester
        .widget<DropdownButton<int>>(find.byType(DropdownButton<int>).first);
    expect(picker.value, 825);
    expect(
        picker.items!.singleWhere((item) => item.value == 825).enabled, false);
    expect(commands, isEmpty);
  });

  for (final slim in [false, true]) {
    testWidgets(
        '${slim ? 'Slim' : 'Screen'} zone picker shows a failed save and keeps Set available for retry',
        (tester) async {
      await tester.pumpWidget(UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
              home: Scaffold(
                  body: Co2PpmRangePickerWidget(
                      deviceId: id, useAmberLabels: slim)))));
      expect(find.text(slim ? 'Green → amber limit' : 'Green Zone (Up to)'),
          findsOneWidget);
      final dropdown = find.byType(DropdownButton<int>).first;
      await tester.tap(dropdown);
      await tester.pumpAndSettle();
      await tester.tap(find.text('850 ppm').last);
      await tester.pumpAndSettle();
      write = (_) async => false;
      await tester.tap(find.text('Set').first);
      await tester.pumpAndSettle();
      expect(find.text('Could not save CO₂ zones. Reconnect and try again.'),
          findsOneWidget);
      expect(find.text('CO₂ PPM Zones updated successfully'), findsNothing);
      expect(stored().greenUpperLimit, 800);
      write = (_) async => true;
      await tester.tap(find.text('Set').last);
      await tester.pumpAndSettle();
      expect(stored().greenUpperLimit, 850);
      expect(commands.length, 2);
    });
  }
}
