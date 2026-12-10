import 'package:airspothealth/core/models/device_data.dart';
import 'package:airspothealth/core/services/device_repository.dart';
import 'package:airspothealth/core/utils/extensions.dart';
import 'package:airspothealth/features/device_graph/models/graph_data_duration.dart';
import 'package:isar_plus/isar_plus.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'device_historical_data_provider.g.dart';

class DeviceHistoryDataRequest {
  final String deviceId;
  final GraphDataDuration duration;

  DeviceHistoryDataRequest(this.deviceId, this.duration);

  @override
  String toString() {
    return 'DeviceHistoryDataRequest(deviceId: $deviceId, duration: $duration)';
  }

  @override
  bool operator ==(Object other) {
    if (other is! DeviceHistoryDataRequest) {
      return false;
    }
    return deviceId == other.deviceId &&
        duration.dateTimeRange == other.duration.dateTimeRange;
  }

  @override
  int get hashCode => Object.hash(deviceId, duration.dateTimeRange);
}

@riverpod
Stream<List<DeviceData>> deviceHistoricalData(
    Ref ref, DeviceHistoryDataRequest request) {
  final range = request.duration.dateTimeRange;
  final end = range.end.isToday ? DateTime.now().endOfDay : range.end;
  final repository = ref.watch(deviceRepositoryProvider(request.deviceId));
  return _watchQuery(repository, range.start, end, () => ref.mounted);
}

Stream<List<DeviceData>> _watchQuery(DeviceRepository repository,
    DateTime start, DateTime end, bool Function() active) async* {
  if (!active()) return;
  final query = repository.historyQuery(start, end);
  try {
    await for (final _ in query.watchLazy(fireImmediately: true)) {
      if (!active()) break;
      yield await query.findAllAsync();
    }
  } finally {
    query.close();
  }
}

@riverpod
({DeviceData? min, DeviceData? max}) deviceReadingExtrema(
    Ref ref, DeviceHistoryDataRequest request) {
  final readings = ref.watch(deviceHistoricalDataProvider(request)).value;
  DeviceData? min;
  DeviceData? max;
  for (final value in readings ?? const <DeviceData>[]) {
    if (min == null || value.value <= min.value) min = value;
    if (max == null || value.value >= max.value) max = value;
  }
  return (min: min, max: max);
}
