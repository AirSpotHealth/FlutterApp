import 'package:airspothealth/core/models/notification_preferences.dart';
import 'package:airspothealth/core/models/device_settings.dart';
import 'package:airspothealth/core/models/device_data_type.dart';
import 'dart:async';
import 'dart:io';

import 'package:airspothealth/core/models/device_data.dart';
import 'package:airspothealth/core/providers/isar_service_provider.dart';
import 'package:airspothealth/core/services/device_repository.dart';
import 'package:airspothealth/core/services/isar_service.dart';
import 'package:airspothealth/features/device_graph/models/graph_data_duration.dart';
import 'package:airspothealth/features/device_graph/providers/device_historical_data_provider.dart';
import 'package:airspothealth/features/device_graph/providers/device_history_data_request_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:isar_plus/isar_plus.dart';
import 'package:material_ui/material_ui.dart';

import 'history_coverage_test.dart' show initializeHistoryTestDatabase;

class _CountedStorage implements IsarService {
  _CountedStorage(this.isar);
  final Isar isar;
  int reads = 0;

  @override
  IsarCollection<String, DeviceData> get deviceDatas => isar.deviceDatas;

  @override
  T read<T>(T Function(Isar) query) {
    reads++;
    return isar.read(query);
  }

  @override
  Future<T> readAsync<T>(T Function(Isar) query) => isar.readAsync(query);

  @override
  void write(void Function(Isar) update) => isar.write(update);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  setUpAll(initializeHistoryTestDatabase);

  test('3.8.0 alert settings carry forward until the user edits them', () {
    final dir = Directory.systemTemp.createTempSync('airspot-alerts-');
    final db = Isar.open(
        schemas: [NotificationPreferencesSchema],
        directory: dir.path,
        inspector: false);
    addTearDown(() {
      db.close();
      dir.deleteSync(recursive: true);
    });
    final repo = DeviceRepository(_CountedStorage(db), 'desk');
    repo.savePreferences(NotificationPreferences(
      deviceId: 'desk',
      legacyEnabled: true,
      legacyVibration: false,
      showInForeground: false,
      legacyThresholds: const [
        NotificationThreshold(id: 0, co2Threshold: 750, enabled: false),
        NotificationThreshold(id: 1, co2Threshold: 900, enabled: true),
        NotificationThreshold(id: 2, co2Threshold: 1200, enabled: true),
        NotificationThreshold(id: 3, co2Threshold: 1450, enabled: true),
      ],
    ));
    final restored = repo.preferences();
    expect(restored.smartNotificationsEnabled, isTrue);
    expect(restored.vibrationEnabled, isFalse);
    expect(restored.showInForeground, isFalse);
    expect(restored.notifyStuffy, isFalse);
    expect(restored.stuffyThreshold, 750);
    expect(restored.betterThreshold, 900);
    expect(restored.poorThreshold, 1450);
    repo.savePreferences(restored.copyWith(
        smartNotificationsEnabled: false,
        vibrationEnabled: true,
        poorThreshold: 1600));
    final edited = repo.preferences();
    expect(edited.smartNotificationsEnabled, isFalse);
    expect(edited.vibrationEnabled, isTrue);
    expect(edited.poorThreshold, 1600);
  });

  test(
      'home widget counts only the device and local day and keeps inclusive zone limits',
      () async {
    final dir = Directory.systemTemp.createTempSync('airspot-widget-zones-');
    final db = Isar.open(
        schemas: [DeviceDataSchema], directory: dir.path, inspector: false);
    addTearDown(() {
      db.close();
      dir.deleteSync(recursive: true);
    });
    final repo = DeviceRepository(_CountedStorage(db), 'screen');
    final day = DateTime(2026, 10, 4);
    DeviceData reading(int hour, int value,
            {String id = 'screen', DeviceDataType type = DeviceDataType.co2}) =>
        DeviceData(
            deviceId: id,
            dateTime: DateTime(2026, 10, 4, hour),
            value: value,
            type: type.index);
    repo.saveHistory([
      reading(0, 800),
      reading(2, 801),
      reading(12, 1000),
      reading(23, 1001),
      reading(24, 1500),
      reading(8, 1200, id: 'other'),
      reading(9, 400, type: DeviceDataType.sampleHumidity)
    ]);
    final totals = await repo.widgetZones(day, const DeviceThresholds());
    expect((
      totals.totalDataPoints,
      totals.greenPercentage,
      totals.yellowPercentage,
      totals.redPercentage
    ), (
      4,
      25,
      50,
      25
    ));
    expect(
        (totals.dominantZone, totals.dominantZonePercentage), ('yellow', 50));
  });

  test('one seed query serves every live window until a history mutation', () {
    final dir = Directory.systemTemp.createTempSync('reading-window-');
    final isar = Isar.open(
        schemas: IsarService.schemas, directory: dir.path, inspector: false);
    addTearDown(() {
      isar.close();
      dir.deleteSync(recursive: true);
    });
    final storage = _CountedStorage(isar);
    final repo = DeviceRepository(storage, 'screen');
    DeviceData sample(int second) => DeviceData(
        deviceId: 'screen',
        dateTime: DateTime.fromMillisecondsSinceEpoch(second * 1000),
        value: 500 + second);
    repo.saveHistory([sample(0)]);
    expect(repo.latestValue(), 500);
    for (var second = 1; second <= 60; second++) {
      final current = sample(second);
      repo.save(current);
      expect(repo.windowEndingWith(current).last, current.value);
    }
    final last = sample(60);
    repo.save(last);
    expect(
        repo.windowEndingWith(last), [for (var i = 21; i <= 60; i++) 500 + i]);
    final late = sample(5);
    repo.save(late);
    expect(repo.windowEndingWith(late),
        [for (var i = 22; i <= 60; i++) 500 + i, 505]);
    expect(storage.reads, 1);
    repo.saveHistory([sample(72)]);
    expect(repo.latestValue(), 572);
    expect(storage.reads, 2);
    repo.resetHistory(clearReadings: true);
    expect(repo.latestValue(), isNull);
    expect(storage.reads, 3);
  });
  test(
      'graph observes the selected range and releases its query after navigation',
      () async {
    final dir = Directory.systemTemp.createTempSync('graph-observer-');
    final isar = Isar.open(
        schemas: IsarService.schemas, directory: dir.path, inspector: false);
    final storage = _CountedStorage(isar);
    final container = ProviderContainer(
        overrides: [isarServiceProvider.overrideWithValue(storage)]);
    addTearDown(() async {
      container.dispose();
      await Future<void>.delayed(Duration.zero);
      isar.close();
      dir.deleteSync(recursive: true);
    });
    final request = DeviceHistoryDataRequest(
        'screen',
        GraphDataDuration.custom(
            DateTimeRange(start: DateTime(2025), end: DateTime(2026))));
    final provider = deviceHistoricalDataProvider(request);
    final updates = Completer<void>();
    final subscription = container.listen(provider, (_, next) {
      if (next.value?.length == 2 && !updates.isCompleted) updates.complete();
    });
    expect(await container.read(provider.future), isEmpty);
    final repo = DeviceRepository(storage, 'screen');
    repo.saveHistory([
      DeviceData(deviceId: 'screen', dateTime: DateTime(2025, 2), value: 700),
      DeviceData(deviceId: 'screen', dateTime: DateTime(2025, 3), value: 900),
      DeviceData(deviceId: 'other', dateTime: DateTime(2025, 3), value: 1200),
      DeviceData(deviceId: 'screen', dateTime: DateTime(2024), value: 1300),
    ]);
    await updates.future.timeout(const Duration(seconds: 5));
    final extrema = container.read(deviceReadingExtremaProvider(request));
    expect((extrema.min?.value, extrema.max?.value), (700, 900));
    expect(container.read(deviceHistoryDataRequestProvider('screen').exists),
        isFalse);
    subscription.close();
    await container.pump();
    await container.pump();
    expect(container.read(provider.exists), isFalse);
  });
}
