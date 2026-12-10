import 'dart:async';
import 'dart:collection';
import 'dart:typed_data';

import 'package:airspothealth/core/models/ble_device.dart';
import 'package:airspothealth/core/models/device_data.dart';
import 'package:airspothealth/core/models/device_data_type.dart';
import 'package:airspothealth/core/models/device_model.dart';
import 'package:airspothealth/core/models/history_coverage.dart';
import 'package:airspothealth/core/providers/ble_device_communication_provider.dart';
import 'package:airspothealth/core/services/ble_communicator_service.dart';
import 'package:airspothealth/core/services/device_repository.dart';
import 'package:airspothealth/core/services/history_coverage_service.dart';
import 'package:airspothealth/core/utils/app_utils.dart';
import 'package:airspothealth/core/utils/constants.dart';
import 'package:airspothealth/core/utils/device_cmd_utils.dart';
import 'package:airspothealth/core/utils/extensions.dart';
import 'package:airspothealth/features/device_graph/models/graph_data_duration.dart';
import 'package:airspothealth/features/device_graph/providers/ble_device_provider.dart';
import 'package:airspothealth/features/device_settings/models/progress_model.dart';
import 'package:material_ui/material_ui.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'device_history_data_request_provider.g.dart';

// Injectable transport keeps the history state machine testable without BLE.
@Riverpod(keepAlive: true)
Future<bool> Function(Uint8List) historyCommandSender(
        Ref ref, String deviceId) =>
    (command) => ref
        .read(bleDeviceCommunicationProvider(deviceId).notifier)
        .sendCommand(command);

class _HistoryRequest {
  _HistoryRequest(this.range);

  final GraphDataDuration range;
  final completion = Completer<AsyncProgressValue<void>>();
}

@Riverpod(name: 'deviceHistoryDataRequestProvider', keepAlive: true)
class DeviceHistoryDataRequestNotifier
    extends _$DeviceHistoryDataRequestNotifier {
  String get deviceId => arg;

  int? currentPageNumber;
  int? _startPageNumber;
  bool _hasWrappedAround = false;
  int _numberOfPagesFetched = 0;

  int _numberOfBlankPagesFetched = 0;

  DateTimeRange? _requestedDateTimeRange;
  DateTimeRange? pendingDateTimeRange;

  _HistoryRequest? _active;
  _HistoryRequest? _queued;

  bool _isSlim = false;
  final Queue<HistoryCoverage> _missingIntervals = Queue();
  HistoryCoverage? _activeInterval;
  bool _reachedIntervalStart = false;
  int _requestGeneration = 0;

  final List<DeviceData> _dataBuffer = [];
  static final int _batchSize = 400; // Save in batches of 400 records

  static final _unsyncedThresholdDate =
      DateTime.fromMillisecondsSinceEpoch(Constants.syncedTimeThreshold);

  DateTimeRange? _legacyTransfer;
  bool _pausedForUpdate = false;
  Timer? _flushTimer;
  Timer? _timeoutTimer;
  static const _requestTimeout = Duration(seconds: 30);

  @override
  AsyncProgressValue<void> build(String arg) {
    ref.onDispose(() {
      _flushTimer?.cancel();
      _timeoutTimer?.cancel();
      _cancelRequests(const AsyncFailure<void>('History download disposed'));
    });
    return AsyncNone();
  }

  void _startFlushTimer() {
    _flushTimer?.cancel();
    _flushTimer = Timer(const Duration(seconds: 2), _commitData);
  }

  /// Each caller waits for the terminal result of its own range. A graph
  /// observer, a CSV export and cloud sync can share the same transfer.
  Future<AsyncProgressValue<void>> requestForRange(GraphDataDuration range) {
    final active = _active;
    if (active != null && active.range == range) {
      return active.completion.future;
    }
    final queued = _queued;
    if (queued != null && queued.range == range) {
      return queued.completion.future;
    }

    final request = _HistoryRequest(range);
    const superseded =
        AsyncFailure<void>('Another history range was requested');
    if (_legacyTransfer != null) {
      // Legacy Screen completion frames have no range or request identifier.
      queued?.completion.complete(superseded);
      _queued = request;
    } else {
      active?.completion.complete(superseded);
      _active = request;
      if (!_pausedForUpdate) _startRequest(request);
    }
    return request.completion.future;
  }

  void _startRequest(_HistoryRequest request) {
    _requestGeneration++;
    _timeoutTimer?.cancel();
    _flushTimer?.cancel();
    _missingIntervals.clear();
    _activeInterval = null;
    if (!_commitData()) return;
    try {
      if (BleCommunicatorService.instance.communicator(deviceId).isSuspended) {
        _pausedForUpdate = true;
        return;
      }
      final device = ref.read(bleDeviceProvider(deviceId));
      _isSlim = device.deviceModel == DeviceModel.airspotSlim;
      if (!_isSlim && !AppUtils.isNewFirmwareVersion(device.firmwareVersion)) {
        _requestLegacyHistory(request.range);
      } else {
        _requestPagedHistory(request.range, device);
      }
    } catch (error) {
      _fail('Could not start history download: $error');
    }
  }

  void _requestLegacyHistory(GraphDataDuration range) {
    final repository = ref.read(deviceRepositoryProvider(deviceId));
    final saved = repository.savedDevice();
    if (saved == null) {
      _fail('Device is no longer paired');
      return;
    }
    var start = range.dateTimeRange.start;
    var end = start.isToday ? DateTime.now() : range.dateTimeRange.end;
    final covered = saved.lastFetchedDateTimeRange;
    if (covered != null) {
      final startsInside =
          !start.isBefore(covered.start) && !start.isAfter(covered.end);
      final endsInside =
          !end.isBefore(covered.start) && !end.isAfter(covered.end);
      if (startsInside && endsInside) {
        _succeed();
        return;
      }
      if (startsInside) start = covered.end.add(const Duration(seconds: 1));
      if (endsInside) end = covered.start.subtract(const Duration(seconds: 1));
    }
    if (start.isAfter(end)) {
      _succeed();
      return;
    }
    _legacyTransfer = DateTimeRange(start: start, end: end);
    _startTimeoutTimer();
    _sendCommand(
        DeviceCmdUtils.getCo2HistoryOld(startDate: start, endDate: end),
        'Getting historical readings');
  }

  void receiveLegacyReadings(List<DeviceData> readings) {
    if (_legacyTransfer == null) return;
    try {
      ref.read(deviceRepositoryProvider(deviceId)).saveHistory(readings);
      _startTimeoutTimer();
    } catch (error) {
      _fail('Could not save history readings: $error');
    }
  }

  void completeLegacyTransfer() {
    final received = _legacyTransfer;
    if (received == null) return;
    _timeoutTimer?.cancel();
    _legacyTransfer = null;
    try {
      ref
          .read(deviceRepositoryProvider(deviceId))
          .recordFetchedRange(received.start, received.end);
    } catch (error) {
      _fail('Could not save download coverage: $error');
      return;
    }
    _succeed();
  }

  void _succeed() {
    const result = AsyncSuccess<void>(null);
    _active!.completion.complete(result);
    final next = _queued;
    _active = next;
    _queued = null;
    if (next == null) {
      state = result;
    } else {
      _startRequest(next);
    }
  }

  void _requestPagedHistory(GraphDataDuration duration, BleDevice device) {
    _requestedDateTimeRange = duration.dateTimeRange;

    if (_isSlim) {
      final requested = HistoryCoverageService.requested(
          deviceId, _requestedDateTimeRange!, DateTime.now());
      if (requested != null) {
        _missingIntervals.addAll(
            ref.read(historyCoverageServiceProvider).missing(requested));
      }
      _startNextInterval();
    } else {
      final saved =
          ref.read(deviceRepositoryProvider(deviceId)).savedDevice() ?? device;
      pendingDateTimeRange = _screenRangeToFetch(
          duration.dateTimeRange, saved.lastFetchedDateTimeRange);
      _resetPageCursor();
      _requestData();
    }
  }

  void _startNextInterval() {
    if (_missingIntervals.isEmpty) {
      _finishRequest();
      return;
    }
    _activeInterval = _missingIntervals.removeFirst();
    pendingDateTimeRange = HistoryCoverageService.dateRange(_activeInterval!);
    _reachedIntervalStart = false;
    _resetPageCursor();
    _requestData();
  }

  void _resetPageCursor() {
    currentPageNumber = null;
    _startPageNumber = null;
    _hasWrappedAround = false;
    _numberOfPagesFetched = 0;
    _numberOfBlankPagesFetched = 0;
  }

  void pauseForUpdate() {
    _legacyTransfer = null;
    if (_queued != null) {
      _active?.completion.complete(
          const AsyncFailure<void>('Another history range was requested'));
      _active = _queued;
      _queued = null;
    }
    _pausedForUpdate = true;
    _requestGeneration++;
    _activeInterval = null;
    _missingIntervals.clear();
    _timeoutTimer?.cancel();
    _flushTimer?.cancel();
    if (_commitData()) state = const AsyncNone();
  }

  void resumeAfterUpdate() {
    if (BleCommunicatorService.instance.communicator(deviceId).isSuspended) {
      return;
    }
    if (!_pausedForUpdate) return;
    _pausedForUpdate = false;
    final request = _active;
    if (request != null) _startRequest(request);
  }

  void _requestData() {
    if (BleCommunicatorService.instance.communicator(deviceId).isSuspended) {
      return;
    }
    _startTimeoutTimer();

    if (currentPageNumber == null) {
      _sendCommand(DeviceCmdUtils.getCurrentFlashPage(),
          "Getting the last recorded data");
    } else {
      _sendCommand(DeviceCmdUtils.getCo2History(currentPageNumber!),
          "Getting historical data for page $currentPageNumber");
    }
  }

  void _startTimeoutTimer() {
    _timeoutTimer?.cancel();
    _timeoutTimer = Timer(_requestTimeout,
        () => _fail('Timeout occurred while waiting for device response'));
  }

  void _cancelRequests(AsyncFailure<void> failure) {
    _requestGeneration++;
    _active?.completion.complete(failure);
    _queued?.completion.complete(failure);
    _active = null;
    _queued = null;
    _legacyTransfer = null;
  }

  void _fail(String message) {
    final failure = AsyncFailure<void>(message);
    _cancelRequests(failure);
    _timeoutTimer?.cancel();
    _flushTimer?.cancel();
    _activeInterval = null;
    _missingIntervals.clear();
    state = failure;
  }

  void handleDisconnected() {
    if (state is AsyncInProgress) {
      _fail('Device disconnected before history download completed');
    }
  }

  void _sendCommand(Uint8List command, String message) {
    state = AsyncInProgress(0.1, message: message);
    final generation = _requestGeneration;
    ref.read(historyCommandSenderProvider(deviceId))(command).then((sent) {
      if (generation == _requestGeneration &&
          state is AsyncInProgress &&
          !sent) {
        _fail('Could not send history request');
      }
    }).catchError((Object error) {
      if (generation == _requestGeneration && state is AsyncInProgress) {
        _fail('Could not send history request: $error');
      }
    });
  }

  bool get _receivingPages =>
      _active != null &&
      !_pausedForUpdate &&
      _legacyTransfer == null &&
      state is AsyncInProgress &&
      !BleCommunicatorService.instance.communicator(deviceId).isSuspended;

  void receiveHistoryPointer(int page) {
    if (!_receivingPages || currentPageNumber != null) return;
    currentPageNumber = page;
    _startPageNumber = page;
    _requestData();
  }

  void invalidHistoryReply() {
    if (_receivingPages && _isSlim) {
      _fail('Invalid Slim history response; please retry');
    }
  }

  void receiveHistoryPage(List<DeviceData> deviceDataList, {int? pageNumber}) {
    if (!_receivingPages) return;
    if (deviceDataList.isEmpty) {
      if (_isSlim) {
        invalidHistoryReply();
      } else {
        _finishPagedTransfer();
      }
      return;
    }
    if (currentPageNumber == null ||
        (_isSlim && pageNumber != currentPageNumber)) {
      return;
    }
    _timeoutTimer?.cancel();
    if (_isSlim) {
      _reachedIntervalStart |= deviceDataList.any((record) =>
          record.type != DeviceDataType.empty.index &&
          record.dateTime.isAfter(_unsyncedThresholdDate) &&
          !record.dateTime.isAfter(pendingDateTimeRange!.start));
    }

    _numberOfPagesFetched++;
    currentPageNumber = (currentPageNumber ?? 0) - 1;

    if (currentPageNumber! < 0) {
      if (_hasWrappedAround || _shouldStopRingWrap()) {
        if (!_saveData(deviceDataList)) return;
        _finishPagedTransfer();
        return;
      }
      _hasWrappedAround = true;
      currentPageNumber = Constants.maxFlashPageIndex;
    }

    if (!_saveData(deviceDataList)) return;

    if (_shouldFetchMoreData(deviceDataList)) {
      _requestData();
    } else {
      _finishPagedTransfer();
    }
  }

  bool _saveData(List<DeviceData> deviceDataList) {
    // check if the whole data is empty i.e every value is 0
    if (deviceDataList.every((data) => data.value == 0)) {
      return true;
    }

    _dataBuffer.addAll(deviceDataList
        .where((data) => data.type != DeviceDataType.empty.index));

    if (_dataBuffer.length >= _batchSize) {
      return _commitData();
    } else {
      _startFlushTimer(); // Ensure it gets saved if no more data arrives
    }
    return true;
  }

  bool _commitData() {
    if (_dataBuffer.isEmpty) return true;

    try {
      ref.read(deviceRepositoryProvider(deviceId)).saveHistory(_dataBuffer);
    } catch (e) {
      _fail('Could not save history readings: $e');
      return false;
    }

    _dataBuffer.clear();
    return true;
  }

  /// Skip wrapping from page 0 → 16382 when the write pointer is still in the
  /// low part of flash (partially-filled log). Full ring buffers need one wrap.
  bool _shouldStopRingWrap() {
    final start = _startPageNumber;
    if (start == null) {
      return true;
    }
    return start < Constants.maxFlashPageIndex;
  }

  bool _shouldFetchMoreData(List<DeviceData> deviceDataList) {
    final DateTime firstDateTime = deviceDataList
        .firstWhere(
          (element) => element.type == DeviceDataType.co2.index,
          orElse: () => deviceDataList.first,
        )
        .dateTime;

    if (pendingDateTimeRange == null) {
      return false;
    }

    // Check if the data is within the requested range
    if (firstDateTime.isAfter(_unsyncedThresholdDate) &&
        firstDateTime.isBefore(pendingDateTimeRange!.start)) {
      return false;
    }

    // if the first date is the date of the empty data, then we don't need to fetch more data
    if (firstDateTime.isAfter(DateTime(2100))) {
      _numberOfBlankPagesFetched += 1;
      if (_numberOfBlankPagesFetched > 2) {
        _numberOfBlankPagesFetched = 0;
        return false;
      }

      return true;
    }

    if (_numberOfPagesFetched >= Constants.maxFlashPageCount) {
      return false;
    }

    _numberOfBlankPagesFetched = 0;
    return true;
  }

  void _finishPagedTransfer() {
    _timeoutTimer?.cancel();
    _flushTimer?.cancel();

    // Save any remaining buffered data
    if (!_commitData()) return;

    if (_isSlim && _activeInterval != null) {
      try {
        // A scan stopped by the existing flash/blank-page limit cannot prove
        // the entire requested interval was examined. Leave it retryable.
        if (_reachedIntervalStart) {
          ref.read(historyCoverageServiceProvider).complete(_activeInterval!);
        }
      } catch (error) {
        _fail('Could not save download coverage: $error');
        return;
      }
      _activeInterval = null;
      _startNextInterval();
      return;
    }
    _finishRequest();
  }

  void _finishRequest() {
    if (!_isSlim) {
      final range = _requestedDateTimeRange!;
      try {
        ref
            .read(deviceRepositoryProvider(deviceId))
            .recordFetchedRange(range.start, range.end);
      } catch (error) {
        _fail('Could not save download coverage: $error');
        return;
      }
    }
    _requestedDateTimeRange = null;
    pendingDateTimeRange = null;
    _resetPageCursor();
    _succeed();
  }

  DateTimeRange? _screenRangeToFetch(
      DateTimeRange requested, DateTimeRange? fetched) {
    if (fetched == null) return requested;
    final start = requested.start;
    final end = requested.end;
    if (!start.isBefore(fetched.start) && !end.isAfter(fetched.end)) {
      return null;
    }
    if (!start.isBefore(fetched.end) || !end.isAfter(fetched.start)) {
      return requested;
    }
    const second = Duration(seconds: 1);
    if (start.isBefore(fetched.start)) {
      return DateTimeRange(start: start, end: fetched.start.subtract(second));
    }
    return DateTimeRange(start: fetched.end.add(second), end: end);
  }

  void clear() {
    _cancelRequests(const AsyncFailure<void>('History download cancelled'));
    _activeInterval = null;
    _missingIntervals.clear();
    _dataBuffer.clear();
    _timeoutTimer?.cancel();
    _flushTimer?.cancel();
    _resetPageCursor();
    _requestedDateTimeRange = null;
    pendingDateTimeRange = null;
    state = const AsyncNone();
  }
}
