import 'dart:async';
import 'dart:io';

import 'package:airspothealth/core/models/device_settings.dart';
import 'package:airspothealth/core/models/device_ui_mode.dart';
import 'package:airspothealth/core/providers/ble_device_communication_provider.dart';
import 'package:airspothealth/core/providers/device_settings_provider.dart';
import 'package:airspothealth/core/providers/isar_service_provider.dart';
import 'package:airspothealth/features/device_settings/widgets/calibration_target_widget.dart';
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
  const id = 'settings-test';
  late Directory directory;
  late Isar db;
  late ProviderContainer container;
  late DeviceSettingsNotifier actions;
  late List<List<int>> frames;
  late Future<bool> Function() transport;

  setUp(() {
    directory = Directory.systemTemp.createTempSync('settings-writes-');
    db = Isar.open(
        schemas: [DeviceSettingsSchema],
        directory: directory.path,
        inspector: false);
    db.write((isar) => isar.deviceSettings.put(DeviceSettings(deviceId: id)));
    frames = [];
    transport = () async => true;
    container = ProviderContainer(overrides: [
      isarServiceProvider.overrideWithValue(SettingsTestStorage(db)),
      bleDeviceCommunicationProvider(id)
          .overrideWith(() => SettingsTestTransport((bytes) {
                frames.add(bytes);
                return transport();
              })),
    ]);
    actions = container.read(deviceSettingsProvider(id).notifier);
  });
  tearDown(() async {
    container.dispose();
    await Future<void>.delayed(Duration.zero);
    db.close();
    directory.deleteSync(recursive: true);
  });

  test('charging opt-out is saved for one device without a Bluetooth write',
      () {
    const secondId = 'other-device';
    db.write(
        (isar) => isar.deviceSettings.put(DeviceSettings(deviceId: secondId)));
    expect(container.read(deviceSettingsProvider(id)).chargingAlertsMuted,
        isFalse);
    actions.updateSetting(
        (settings) => settings.copyWith(chargingAlertsMuted: true));
    actions.updateSetting((settings) => settings.copyWith(autoConnect: true));
    container.invalidate(deviceSettingsProvider(id));
    expect(
        container.read(deviceSettingsProvider(id)).chargingAlertsMuted, isTrue);
    expect(db.deviceSettings.get(secondId)!.chargingAlertsMuted, isFalse);
    expect(frames, isEmpty);
  });

  test(
      'explicit settings actions keep their wire bytes and skip unchanged values',
      () async {
    await actions.setAlarm(true);
    await actions.setAlarm(true);
    await actions.setVibration(true);
    await actions.setPowerMode(PowerMode.high);
    await actions.setContinuousScreen(true);
    await actions.setCalibrationTarget(650);
    await actions.setGraph(mode: UIMode.bar, min: 400, max: 2000);
    await actions.setGraph(max: 3000);
    await actions.setDnd(
        enabled: true,
        start: DateTime(2026, 1, 1, 22, 5),
        end: DateTime(2026, 1, 2, 6, 15));
    await actions.setDnd(end: DateTime(2026, 1, 2, 7, 30));
    await actions.setDnd(enabled: false);
    await actions.setScaling(1.25);
    await actions.setFlightMode(true);
    expect(frames, [
      frame(2, [1]),
      frame(3, [1]),
      frame(5, [3]),
      frame(0x0e, [1]),
      frame(0x0d, [2, 0x8a]),
      frame(0x28, [1, 7, 0xd0, 1, 0x90]),
      frame(0x28, [1, 11, 0xb8, 1, 0x90]),
      frame(0x22, [1, 22, 5, 6, 15]),
      frame(0x22, [1, 22, 5, 7, 30]),
      frame(0x22, [0]),
      frame(0x31, [0x3f, 0xa0, 0, 0]),
      frame(0x32, [1]),
    ]);
    expect(db.deviceSettings.get(id)!.graphMinValue, 400);
  });

  test(
      'clock and automatic calibration keep their commands in both toggle directions',
      () async {
    await actions.setAutoCalibration(true);
    await actions.setAutoCalibration(false);
    final started = DateTime.now();
    await actions.setAutoSyncTime(false);
    await actions.setAutoSyncTime(true);
    final finished = DateTime.now();
    expect(frames.take(2), [
      frame(0x11, [1]),
      frame(0x11, [0])
    ]);
    int wallSeconds(DateTime now) =>
        now.millisecondsSinceEpoch ~/ 1000 + now.timeZoneOffset.inSeconds;
    for (final bytes in frames.skip(2)) {
      final payload = bytes.sublist(4, 8);
      expect(bytes, frame(0x04, payload));
      final timestamp =
          payload.fold<int>(0, (sum, octet) => (sum << 8) | octet);
      expect(timestamp,
          inInclusiveRange(wallSeconds(started), wallSeconds(finished)));
    }
    expect(frames.length, 4);
  });

  test('a failed or competing write cannot mark a power mode as saved',
      () async {
    final pending = Completer<bool>();
    transport = () => pending.future;
    final save = actions.setPowerMode(PowerMode.high);
    await expectLater(
        actions.setPowerMode(PowerMode.low), throwsA(isA<DeviceSettingBusy>()));
    expect(db.deviceSettings.get(id)!.powerMode, PowerMode.onDemand);
    pending.complete(false);
    await expectLater(save, throwsStateError);
    expect(db.deviceSettings.get(id)!.powerMode, PowerMode.onDemand);
    final retry = Completer<bool>();
    transport = () => retry.future;
    final success = actions.setPowerMode(PowerMode.high);
    actions.updateSetting((s) => s.copyWith(autoConnect: false));
    retry.complete(true);
    await success;
    final saved = db.deviceSettings.get(id)!;
    expect((saved.powerMode, saved.autoConnect), (PowerMode.high, false));
    expect(frames.length, 2);
  });

  test('forget during a write cannot recreate removed device settings',
      () async {
    final pending = Completer<bool>();
    transport = () => pending.future;
    final saving = actions.setCalibrationTarget(550);
    container.invalidate(deviceSettingsProvider(id));
    db.write((isar) => isar.deviceSettings.delete(id));
    pending.complete(true);
    await expectLater(saving, throwsStateError);
    expect(db.deviceSettings.get(id), isNull);
  });

  testWidgets('calibration target reports failure and can retry the same draft',
      (tester) async {
    await tester.pumpWidget(UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(
            home: Scaffold(
                body: CalibrationTargetWidget(
                    deviceId: id, calibrationTarget: 426)))));
    await tester.enterText(find.byType(TextFormField), '600');
    transport = () async => false;
    await tester.tap(find.text('SET'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Could not save'), findsOneWidget);
    expect(find.text('Calibration target updated to 600'), findsNothing);
    expect(db.deviceSettings.get(id)!.recalibrationTarget, 426);
    transport = () async => true;
    await tester.tap(find.text('SET'));
    await tester.pumpAndSettle();
    expect(db.deviceSettings.get(id)!.recalibrationTarget, 600);
    expect(find.text('Calibration target updated to 600'), findsOneWidget);
  });
}
