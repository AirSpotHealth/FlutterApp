import 'dart:async';
import 'dart:io';

import 'package:airspothealth/core/models/device_settings.dart';
import 'package:airspothealth/core/providers/ble_device_communication_provider.dart';
import 'package:airspothealth/core/providers/device_settings_provider.dart';
import 'package:airspothealth/core/providers/isar_service_provider.dart';
import 'package:airspothealth/core/services/isar_service.dart';
import 'package:airspothealth/features/advanced_alarm_settings/advanced_alarm_settings_page.dart';
import 'package:airspothealth/features/advanced_alarm_settings/providers/advanced_alarm_settings_provider.dart';
import 'package:airspothealth/features/advanced_alarm_settings/widgets/alarm_level_row.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:isar_plus/isar_plus.dart';
import 'package:material_ui/material_ui.dart';

import 'history_coverage_test.dart' show initializeHistoryTestDatabase;
import 'slim_test_helpers.dart' show frame;

class _AlarmTransport extends BleDeviceCommunicationNotifier {
  _AlarmTransport(this.write);

  final Future<bool> Function(List<int>) write;
  @override
  int? build(String arg) => null;
  @override
  Future<bool> sendCommand(List<int> command) => write(command);
}

class _SettingsStorage extends Fake implements IsarService {
  _SettingsStorage(this.db);
  final Isar db;
  bool failWrite = false;
  @override
  IsarCollection<String, DeviceSettings> get deviceSettings =>
      db.deviceSettings;
  @override
  T read<T>(T Function(Isar) query) => db.read(query);
  @override
  void write(void Function(Isar) update) {
    if (failWrite) throw StateError('Storage unavailable');
    db.write(update);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(initializeHistoryTestDatabase);
  const id = 'screen';
  final editor = advancedAlarmSettingsProvider(id);
  late Isar db;
  late Directory directory;
  late _SettingsStorage storage;
  late ProviderContainer container;
  late AdvancedAlarmSettingsNotifier actions;
  late ProviderSubscription<AdvancedAlarmSettingsState> sub;
  late List<List<int>> commands;
  late Future<bool> Function(List<int>) write;
  setUp(() {
    directory = Directory.systemTemp.createTempSync('alarm-settings-');
    db = Isar.open(
        schemas: [DeviceSettingsSchema],
        directory: directory.path,
        inspector: false);
    db.write((isar) => isar.deviceSettings.put(DeviceSettings(deviceId: id)));
    commands = [];
    write = (_) async => true;
    storage = _SettingsStorage(db);
    container = ProviderContainer(overrides: [
      isarServiceProvider.overrideWithValue(storage),
      bleDeviceCommunicationProvider(id)
          .overrideWith(() => _AlarmTransport((bytes) {
                commands.add(bytes);
                return write(bytes);
              })),
    ]);
    sub = container.listen(editor, (_, next) {});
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
      'interrupted multi-level save persists successful rows and retries only the rest',
      () async {
    actions.editLevel(0, co2Threshold: 900);
    actions.editLevel(1, repeatCount: 3);
    actions.editLevel(2, enabled: false);
    write = (_) async => commands.length != 2;
    await expectLater(actions.saveLevels(), throwsStateError);
    final first = frame(0x2c, [0, 3, 0x84, 1, 1]);
    final second = frame(0x2c, [1, 3, 0xe8, 3, 1]);
    expect(commands, [first, second]);
    expect(stored().alarmLevels[0].co2Threshold, 900);
    expect(stored().alarmLevels[1].repeatCount, 2);
    expect(stored().alarmLevels[2].enabled, true);
    expect(container.read(editor).hasEdits, true);
    await actions.saveLevels();
    expect(commands, [
      first,
      second,
      second,
      frame(0x2c, [2, 4, 0xb0, 3, 0])
    ]);
    expect(container.read(editor).hasEdits, false);
    await actions.saveLevels();
    expect(commands.length, 4);
  });

  test(
      'reconnect refreshes untouched fields while preserving an edited threshold',
      () async {
    actions.editLevel(0, co2Threshold: 900);
    container
        .read(deviceSettingsProvider(id).notifier)
        .updateSetting((settings) {
      final levels = settings.alarmLevels.toList();
      levels[0] = levels[0].copyWith(repeatCount: 7, enabled: false);
      return settings.copyWith(alarmLevels: levels);
    });
    expect(
        container.read(editor).levels.first,
        const AlarmLevel(
            id: 0, co2Threshold: 900, repeatCount: 7, enabled: false));
    expect(commands, isEmpty);
    await actions.saveLevels();
    expect(commands.single, frame(0x2c, [0, 3, 0x84, 7, 0]));
    expect(stored().alarmLevels.first, container.read(editor).levels.first);
  });

  test('toggling uses one command and merges into the latest Isar record',
      () async {
    final sent = Completer<bool>();
    write = (_) => sent.future;
    final toggle = actions.setScreenOnAlarm(false);
    expect(container.read(editor).busy, true);
    await expectLater(actions.resetToDefaults(), throwsStateError);
    db.write(
        (isar) => isar.deviceSettings.put(stored().copyWith(flightMode: true)));
    sent.complete(true);
    await toggle;
    await actions.setScreenOnAlarm(false);
    await actions.setAlarmOnCo2Fall(true);
    expect(commands, [
      frame(0x2d, [0]),
      frame(0x2e, [1])
    ]);
    expect(stored().screenOnAlarm, false);
    expect(stored().alarmOnCo2Fall, true);
    expect(stored().flightMode, true);
    write = (_) async => false;
    await expectLater(actions.setAlarmOnCo2Fall(false), throwsStateError);
    expect(stored().alarmOnCo2Fall, true);
  });

  test(
      'failed reset keeps the draft; successful reset sends only the master command',
      () async {
    await actions.setScreenOnAlarm(false);
    await actions.setAlarmOnCo2Fall(true);
    actions.editLevel(0, co2Threshold: 900);
    write = (_) async => throw StateError('Bluetooth disconnected');
    await expectLater(actions.resetToDefaults(), throwsStateError);
    expect(container.read(editor).hasEdits, true);
    expect(stored().screenOnAlarm, false);
    expect(stored().alarmOnCo2Fall, true);
    write = (_) async => true;
    await actions.resetToDefaults();
    expect(commands.skip(2), [frame(0x2f, []), frame(0x2f, [])]);
    expect(stored().alarmLevels, defaultAlarmLevels);
    expect(stored().screenOnAlarm, true);
    expect(stored().alarmOnCo2Fall, false);
    expect(container.read(editor).hasEdits, false);
  });

  test('leaving the editor lets an explicit save finish before disposal',
      () async {
    final sent = Completer<bool>();
    write = (_) => sent.future;
    actions.editLevel(0, co2Threshold: 900);
    final save = actions.saveLevels();
    sub.close();
    await container.pump();
    sent.complete(true);
    await save;
    await container.pump();
    expect(container.read(editor.exists), false);
    expect(stored().alarmLevels.first.co2Threshold, 900);
  });

  test('an unsuccessful local commit leaves the level available to retry',
      () async {
    actions.editLevel(0, co2Threshold: 900);
    storage.failWrite = true;
    await expectLater(actions.saveLevels(), throwsStateError);
    expect(stored().alarmLevels.first.co2Threshold, 800);
    expect(container.read(editor).hasEdits, true);
    storage.failWrite = false;
    await actions.saveLevels();
    expect(stored().alarmLevels.first.co2Threshold, 900);
    expect(container.read(editor).hasEdits, false);
  });

  test('forget invalidation prevents a late write from restoring settings',
      () async {
    final sent = Completer<bool>();
    write = (_) => sent.future;
    final toggle = actions.setScreenOnAlarm(false);
    container.invalidate(editor);
    db.write((isar) => isar.deviceSettings.delete(id));
    sent.complete(true);
    await expectLater(toggle, throwsStateError);
    expect(db.deviceSettings.get(id), isNull);
  });

  testWidgets('the Save button retries an edited row after a failed write',
      (tester) async {
    write = (_) async => false;
    await tester.pumpWidget(UncontrolledProviderScope(
        container: container,
        child:
            const MaterialApp(home: AdvancedAlarmSettingsPage(deviceId: id))));
    final toggle = find.descendant(
        of: find.byType(AlarmLevelRow).first, matching: find.byType(Switch));
    await tester.ensureVisible(toggle);
    await tester.tap(toggle);
    await tester.pumpAndSettle();
    expect(commands, isEmpty);
    final save = find.text('Save changes');
    await tester.tap(save);
    await tester.pumpAndSettle();
    expect(find.text('Could not save all alarm levels. Please try again.'),
        findsOneWidget);
    expect(save, findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    write = (_) async => true;
    await tester.tap(save);
    await tester.pumpAndSettle();
    expect(find.text('Alarm level changes saved'), findsOneWidget);
    expect(save, findsNothing);
    expect(commands, List.filled(2, frame(0x2c, [0, 3, 0x20, 1, 0])));
  });

  testWidgets('a failed reset shows failure and never reports success',
      (tester) async {
    write = (_) async => false;
    await tester.pumpWidget(UncontrolledProviderScope(
        container: container,
        child:
            const MaterialApp(home: AdvancedAlarmSettingsPage(deviceId: id))));
    await tester.tap(find.byTooltip('Reset to Defaults'));
    await tester.pumpAndSettle();
    expect(
        find.text('Could not reset alarm settings. Reconnect and try again.'),
        findsOneWidget);
    expect(find.text('All advanced settings reset to defaults'), findsNothing);
    expect(commands, [frame(0x2f, [])]);
  });
}
