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
  void write(void Function(Isar) update) => isar.write(update);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  setUpAll(initializeHistoryTestDatabase);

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
