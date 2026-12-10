import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:airspothealth/core/models/ble_device.dart';
import 'package:airspothealth/core/models/device_data.dart';
import 'package:airspothealth/core/models/device_model.dart';
import 'package:airspothealth/core/models/history_coverage.dart';
import 'package:airspothealth/core/providers/isar_service_provider.dart';
import 'package:airspothealth/core/services/history_coverage_service.dart';
import 'package:airspothealth/core/services/isar_service.dart';
import 'package:airspothealth/features/device_graph/models/graph_data_duration.dart';
import 'package:airspothealth/features/device_graph/providers/ble_device_provider.dart';
import 'package:airspothealth/features/device_graph/providers/device_history_data_request_provider.dart';
import 'package:airspothealth/features/device_graph/providers/device_historical_data_provider.dart';
import 'package:airspothealth/features/device_settings/models/progress_model.dart';
import 'package:airspothealth/features/device_settings/providers/device_data_download_provider.dart';
import 'package:airspothealth/features/device_graph/providers/graph_range_provider.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:isar_plus/isar_plus.dart';

import 'history_coverage_test.dart' show initializeHistoryTestDatabase;

class TestIsarService implements IsarService {
  TestIsarService(this.isar);
  final Isar isar;
  bool failWrites = false;
  @override
  T read<T>(T Function(Isar) fn) => isar.read(fn);
  @override
  IsarCollection<String, DeviceData> get deviceDatas => isar.deviceDatas;
  @override
  void write(void Function(Isar) fn) {
    if (failWrites) throw StateError('disk write failed');
    isar.write(fn);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class FailingCoverageService extends HistoryCoverageService {
  FailingCoverageService(super.isar);
  @override
  void complete(HistoryCoverage interval) =>
      throw StateError('coverage write failed');
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory directory;
  late Isar isar;
  late TestIsarService storage;
  late HistoryCoverageService coverage;
  late ProviderContainer container;
  late List<Uint8List> commands;
  final provider = deviceHistoryDataRequestProvider('slim');

  DateTime day(int value) => DateTime.utc(2026, 9, value);
  GraphDataDuration range(int start, int end) =>
      GraphDataDuration.custom(DateTimeRange(
          start: day(start),
          end: day(end).subtract(const Duration(seconds: 1))));
  HistoryCoverage interval(int start, int end) => HistoryCoverage(
      deviceId: 'slim',
      startSecond: day(start).millisecondsSinceEpoch ~/ 1000,
      endSecond: day(end).millisecondsSinceEpoch ~/ 1000);
  List<DeviceData> readings(int start, int end) => [
        DeviceData(deviceId: 'slim', dateTime: day(start), value: 700),
        DeviceData(deviceId: 'slim', dateTime: day(end), value: 800),
      ];
  ProviderContainer createContainer(
          {DeviceModel model = DeviceModel.airspotSlim,
          String? version,
          Future<bool> Function(Uint8List)? send}) =>
      ProviderContainer(overrides: [
        isarServiceProvider.overrideWithValue(storage),
        historyCoverageServiceProvider.overrideWithValue(coverage),
        bleDeviceProvider('slim').overrideWithValue(BleDevice(
            deviceId: 'slim',
            name: 'Slim',
            address: 'address',
            platform: 'test',
            firmwareVersion: version ??
                (model == DeviceModel.airspotSlim ? '0.17.1' : '3.0.0'),
            deviceModelValue: model.index,
            // Deliberately misleading legacy coverage.
            lastFetchedStartDate: day(1),
            lastFetchedEndDate: day(10))),
        historyCommandSenderProvider('slim').overrideWithValue(send ??
            (command) async {
              commands.add(command);
              return true;
            }),
      ]);

  setUpAll(initializeHistoryTestDatabase);
  setUp(() {
    directory = Directory.systemTemp.createTempSync('slim-history-');
    isar = Isar.open(
        schemas: [DeviceDataSchema, BleDeviceSchema, HistoryCoverageSchema],
        directory: directory.path,
        inspector: false);
    storage = TestIsarService(isar);
    coverage = HistoryCoverageService(isar);
    commands = [];
    container = createContainer();
  });
  tearDown(() async {
    container.dispose();
    // Riverpod cancels subscriptions asynchronously. Let the native query
    // watcher release its handle before closing this test's Isar instance.
    await Future<void>.delayed(Duration.zero);
    isar.close();
    directory.deleteSync(recursive: true);
  });

  test('observing stored history sends no commands until a range is requested',
      () async {
    storage.write((isar) => isar.deviceDatas.putAll(readings(1, 2)));
    final graph = deviceHistoricalDataProvider(
        DeviceHistoryDataRequest('slim', range(1, 3)));
    final graphUpdated = Completer<void>();
    final listener = container.listen(graph, (_, next) {
      if (!graphUpdated.isCompleted && next.value?.length == 3) {
        graphUpdated.complete();
      }
    });
    try {
      final data = await container.read(graph.future);
      expect(data.map((record) => record.value), [700, 800]);
      expect(container.read(graph).hasError, false);
      expect(commands, isEmpty);
      container.read(provider.notifier).requestForRange(range(1, 3));
      expect(container.read(provider), isA<AsyncInProgress>());
      expect(commands, hasLength(1));

      storage.write((isar) => isar.deviceDatas.put(DeviceData(
          deviceId: 'slim',
          dateTime: day(2).add(const Duration(hours: 1)),
          value: 900)));
      await graphUpdated.future.timeout(const Duration(seconds: 5));
      expect(container.read(graph).requireValue.map((record) => record.value),
          [700, 800, 900]);
    } finally {
      listener.close();
    }
  });

  test('disposing graph initialization does not start a download', () async {
    final graph = deviceHistoricalDataProvider(
        DeviceHistoryDataRequest('slim', range(1, 3)));
    container.read(graph);
    container.dispose();
    container = createContainer();
    await Future<void>.value();
    expect(commands, isEmpty);
  });

  test('day 1 and day 4 downloads leave day 2 and 3 eligible', () {
    final sync = container.read(provider.notifier);
    for (final d in [1, 4]) {
      sync.requestForRange(range(d, d + 1));
      sync.receiveHistoryPointer(1);
      sync.receiveHistoryPage(readings(d - 1, d), pageNumber: 1);
      expect(container.read(provider), isA<AsyncSuccess>());
    }
    expect(coverage.missing(interval(1, 5)).single.startSecond,
        interval(2, 4).startSecond);
    expect(coverage.missing(interval(1, 5)).single.endSecond,
        interval(2, 4).endSecond);
    sync.requestForRange(range(2, 4));
    expect(sync.pendingDateTimeRange!.start, day(2));
    sync.receiveHistoryPointer(1);
    sync.receiveHistoryPage(readings(1, 3), pageNumber: 1);
    expect(coverage.missing(interval(1, 5)), isEmpty);
    final count = commands.length;
    sync.requestForRange(range(1, 5));
    expect(commands.length, count);
    expect(container.read(provider), isA<AsyncSuccess>());
  });

  test('missing intervals on both sides run sequentially', () {
    coverage.complete(interval(2, 3));
    final sync = container.read(provider.notifier);
    sync.requestForRange(range(1, 4));
    expect(sync.pendingDateTimeRange!.start, day(1));
    sync.receiveHistoryPointer(1);
    sync.receiveHistoryPage(readings(0, 1), pageNumber: 1);
    expect(container.read(provider), isA<AsyncInProgress>());
    expect(sync.pendingDateTimeRange!.start, day(3));
    sync.receiveHistoryPointer(1);
    sync.receiveHistoryPage(readings(2, 3), pageNumber: 1);
    expect(container.read(provider), isA<AsyncSuccess>());
    expect(coverage.missing(interval(1, 4)), isEmpty);
  });

  testWidgets('timeout ignores late pages and remains retryable after restart',
      (tester) async {
    final sync = container.read(provider.notifier);
    sync.requestForRange(range(2, 3));
    sync.receiveHistoryPointer(1);
    await tester.pump(const Duration(seconds: 31));
    expect(container.read(provider), isA<AsyncFailure>());
    sync.receiveHistoryPage(readings(1, 2), pageNumber: 1);
    expect(isar.historyCoverages.count(), 0);
    container.dispose();
    container = createContainer();
    container.read(provider.notifier).requestForRange(range(2, 3));
    expect(container.read(provider), isA<AsyncInProgress>());
    container.read(provider.notifier).clear();
  });

  test('failure in a later interval preserves only earlier completed coverage',
      () {
    coverage.complete(interval(2, 3));
    final sync = container.read(provider.notifier);
    sync.requestForRange(range(1, 4));
    sync.receiveHistoryPointer(1);
    sync.receiveHistoryPage(readings(0, 1), pageNumber: 1);
    sync.invalidHistoryReply();
    expect(container.read(provider), isA<AsyncFailure>());
    expect(coverage.missing(interval(1, 4)).single.startSecond,
        interval(3, 4).startSecond);
  });

  test(
      'coverage write failure preserves readings and leaves the interval retryable',
      () {
    container.dispose();
    coverage = FailingCoverageService(isar);
    container = createContainer();
    final sync = container.read(provider.notifier);
    sync.requestForRange(range(2, 3));
    sync.receiveHistoryPointer(1);
    sync.receiveHistoryPage(readings(1, 2), pageNumber: 1);
    expect(container.read(provider), isA<AsyncFailure>());
    expect(isar.deviceDatas.count(), 2);
    expect(isar.historyCoverages.count(), 0);
    expect(coverage.missing(interval(2, 3)), hasLength(1));
  });

  test('cancel, malformed response and stale page cannot certify coverage', () {
    final sync = container.read(provider.notifier);
    sync.requestForRange(range(2, 3));
    sync.receiveHistoryPointer(1);
    sync.receiveHistoryPage(readings(1, 2), pageNumber: 5);
    expect(sync.currentPageNumber, 1);
    sync.clear();
    sync.receiveHistoryPage(readings(1, 2), pageNumber: 1);
    expect(container.read(provider), isA<AsyncNone>());
    sync.requestForRange(range(2, 3));
    sync.invalidHistoryReply();
    expect(container.read(provider), isA<AsyncFailure>());
    expect(isar.historyCoverages.count(), 0);
  });

  test('disconnect or update pause cannot certify a pending scan', () {
    final sync = container.read(provider.notifier);
    sync.requestForRange(range(2, 3));
    sync.receiveHistoryPointer(1);
    sync.handleDisconnected();
    sync.receiveHistoryPage(readings(1, 2), pageNumber: 1);
    expect(container.read(provider), isA<AsyncFailure>());
    sync.requestForRange(range(2, 3));
    sync.receiveHistoryPointer(1);
    sync.pauseForUpdate();
    sync.receiveHistoryPage(readings(1, 2), pageNumber: 1);
    expect(container.read(provider), isA<AsyncNone>());
    expect(isar.historyCoverages.count(), 0);
  });

  test('failed readings write prevents success and coverage; retry saves once',
      () {
    final sync = container.read(provider.notifier);
    sync.requestForRange(range(2, 3));
    sync.receiveHistoryPointer(1);
    storage.failWrites = true;
    sync.receiveHistoryPage(readings(1, 2), pageNumber: 1);
    expect(container.read(provider), isA<AsyncFailure>());
    expect(isar.historyCoverages.count(), 0);
    expect(isar.deviceDatas.count(), 0);
    storage.failWrites = false;
    sync.requestForRange(range(2, 3));
    sync.receiveHistoryPointer(1);
    sync.receiveHistoryPage(readings(1, 2), pageNumber: 1);
    expect(container.read(provider), isA<AsyncSuccess>());
    expect(isar.deviceDatas.count(), 2);
    expect(coverage.missing(interval(2, 3)), isEmpty);
  });

  test(
      'reaching page zero before the requested start leaves coverage unverified',
      () {
    final sync = container.read(provider.notifier);
    sync.requestForRange(range(1, 4));
    sync.receiveHistoryPointer(0);
    sync.receiveHistoryPage(readings(2, 3), pageNumber: 0);
    expect(isar.deviceDatas.count(), 2);
    expect(isar.historyCoverages.count(), 0);
  });

  test(
      'legacy Screen certifies only a completed transfer and preserves alias edits',
      () async {
    container.dispose();
    container =
        createContainer(model: DeviceModel.airspotScreen, version: '2.2.0');
    final screen = container
        .read(bleDeviceProvider('slim'))
        .copyWith(clearFetchDates: true);
    storage.write((isar) => isar.bleDevices.put(screen));
    final sync = container.read(provider.notifier);
    final first = range(2, 3);
    sync.requestForRange(first);
    sync.requestForRange(first);
    expect(commands.length, 1);
    sync.receiveLegacyReadings(readings(2, 3));
    sync.handleDisconnected();
    sync.completeLegacyTransfer();
    expect(isar.bleDevices.get('slim')!.lastFetchedStartDate, isNull);
    expect(isar.deviceDatas.count(), 2);

    sync.requestForRange(first);
    sync.requestForRange(range(3, 4));
    expect(commands.length, 2);
    storage
        .write((isar) => isar.bleDevices.put(screen.copyWith(alias: 'Office')));
    sync.completeLegacyTransfer();
    expect(commands.length, 3);
    expect(isar.bleDevices.get('slim')!.alias, 'Office');
    expect(isar.bleDevices.get('slim')!.lastFetchedEndDate!.toUtc(),
        first.dateTimeRange.end);
    sync.completeLegacyTransfer();
    sync.requestForRange(range(2, 4));
    expect(commands.length, 3);
    expect(container.read(provider), isA<AsyncSuccess>());
    expect(isar.historyCoverages.count(), 0);
  });

  test('legacy Screen storage failure leaves the received range retryable', () {
    container.dispose();
    container =
        createContainer(model: DeviceModel.airspotScreen, version: '2.2.0');
    final screen = container
        .read(bleDeviceProvider('slim'))
        .copyWith(clearFetchDates: true);
    storage.write((isar) => isar.bleDevices.put(screen));
    final sync = container.read(provider.notifier);
    sync.requestForRange(range(2, 3));
    storage.failWrites = true;
    sync.receiveLegacyReadings(readings(2, 3));
    storage.failWrites = false;
    sync.completeLegacyTransfer();
    expect(container.read(provider), isA<AsyncFailure>());
    expect(isar.bleDevices.get('slim')!.lastFetchedStartDate, isNull);
    sync.requestForRange(range(2, 3));
    expect(commands.length, 2);
  });

  test('overlapping paged requests settle independently of stale writes',
      () async {
    final writes = <Completer<bool>>[];
    container.dispose();
    container = createContainer(send: (command) {
      final pending = Completer<bool>();
      writes.add(pending);
      return pending.future;
    });
    final history = container.read(provider.notifier);
    final first = history.requestForRange(range(1, 2));
    expect(history.requestForRange(range(1, 2)), same(first));
    final second = history.requestForRange(range(3, 4));
    expect(await first, isA<AsyncFailure<void>>());
    writes.first.complete(false);
    await Future<void>.value();
    expect(container.read(provider), isA<AsyncInProgress>());
    history.receiveHistoryPointer(1);
    history.receiveHistoryPage(readings(2, 3), pageNumber: 1);
    expect(await second, isA<AsyncSuccess<void>>());
    for (final write in writes.skip(1)) {
      write.complete(true);
    }
  });

  test('legacy Screen serializes waiters and only certifies their own range',
      () async {
    container.dispose();
    container =
        createContainer(model: DeviceModel.airspotScreen, version: '2.2.0');
    storage.write((isar) => isar.bleDevices.put(container
        .read(bleDeviceProvider('slim'))
        .copyWith(clearFetchDates: true)));
    final history = container.read(provider.notifier);
    final first = history.requestForRange(range(2, 3));
    final skipped = history.requestForRange(range(3, 4));
    final last = history.requestForRange(range(4, 5));
    expect(history.requestForRange(range(4, 5)), same(last));
    expect(await skipped, isA<AsyncFailure<void>>());
    expect(commands, hasLength(1));
    history.completeLegacyTransfer();
    expect(await first, isA<AsyncSuccess<void>>());
    expect(commands, hasLength(2));
    history.handleDisconnected();
    history.receiveLegacyReadings(readings(4, 5));
    history.completeLegacyTransfer();
    expect(await last, isA<AsyncFailure<void>>());
    expect(isar.deviceDatas.count(), 0);
    expect(isar.bleDevices.get('slim')!.lastFetchedEndDate!.toUtc(),
        range(2, 3).dateTimeRange.end);
  });

  test(
      'firmware handoff resumes the same waiter and disposal settles a pending request',
      () async {
    final history = container.read(provider.notifier);
    final pending = history.requestForRange(range(2, 3));
    history.pauseForUpdate();
    expect(history.requestForRange(range(2, 3)), same(pending));
    history.resumeAfterUpdate();
    history.receiveHistoryPointer(1);
    history.receiveHistoryPage(readings(1, 2), pageNumber: 1);
    expect(await pending, isA<AsyncSuccess<void>>());
    final interrupted = history.requestForRange(range(5, 6));
    container.dispose();
    container = createContainer();
    expect(await interrupted, isA<AsyncFailure<void>>());
  });

  test('clearing a Screen download discards buffered and late pages', () async {
    container.dispose();
    container = createContainer(model: DeviceModel.airspotScreen);
    final history = container.read(provider.notifier);
    final first = history.requestForRange(range(11, 20));
    history.receiveHistoryPointer(3);
    history.receiveHistoryPage(readings(18, 19));
    history.clear();
    history.receiveHistoryPage(readings(16, 17));
    expect(await first, isA<AsyncFailure<void>>());
    final second = history.requestForRange(range(2, 3));
    history.receiveHistoryPointer(1);
    history.receiveHistoryPage(readings(2, 3));
    expect(await second, isA<AsyncSuccess<void>>());
    expect(isar.deviceDatas.count(), 2);
  });

  test('changing the requested range cannot export a different download',
      () async {
    final export = deviceDataDownloadProvider('slim');
    final sub = container.listen(export, (_, next) {});
    addTearDown(sub.close);
    container.read(graphDurationProvider.notifier).setDuration(range(1, 2));
    final download = container.read(export.notifier).downloadDeviceData();
    final history = container.read(provider.notifier);
    history.requestForRange(range(3, 4));
    history.receiveHistoryPointer(1);
    history.receiveHistoryPage(readings(2, 3), pageNumber: 1);
    await download;
    expect(container.read(export), isA<AsyncFailure>());
    expect(container.read(provider), isA<AsyncSuccess>());
  });

  test('Screen continues using legacy dates without creating Slim coverage',
      () {
    container.dispose();
    container = createContainer(model: DeviceModel.airspotScreen);
    final sync = container.read(provider.notifier);
    sync.requestForRange(range(2, 3));
    sync.receiveHistoryPointer(1);
    sync.receiveHistoryPage(readings(2, 3));
    expect(container.read(provider), isA<AsyncSuccess>());
    expect(isar.historyCoverages.count(), 0);
  });
}
