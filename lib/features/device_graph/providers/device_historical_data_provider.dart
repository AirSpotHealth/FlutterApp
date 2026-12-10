import 'dart:async';

import 'package:airspothealth/core/models/device_data.dart';
import 'package:airspothealth/core/models/device_data_type.dart';
import 'package:airspothealth/core/providers/isar_service_provider.dart';
import 'package:airspothealth/core/services/isar_service.dart';
import 'package:airspothealth/core/utils/extensions.dart';
import 'package:airspothealth/features/device_graph/models/graph_data_duration.dart';
import 'package:material_ui/material_ui.dart';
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
    return deviceId == other.deviceId && duration == other.duration;
  }

  @override
  int get hashCode => deviceId.hashCode ^ duration.hashCode;
}

@Riverpod(name: 'deviceHistoricalDataProvider')
class DeviceHistoricalDataNotifier extends _$DeviceHistoricalDataNotifier {
  IsarService get _isarService => ref.read(isarServiceProvider);

  String get deviceId => arg.deviceId;

  GraphDataDuration get duration => arg.duration;

  Iterable<dynamic> get values => state.value?.map((e) => e.value) ?? [];

  DeviceData? get maxValue {
    if (state.value == null) {
      return null;
    }

    if (state.value!.isEmpty) {
      return null;
    }

    return state.value?.reduce(
        (value, element) => value.value > element.value ? value : element);
  }

  DeviceData? get minValue {
    if (state.value == null) {
      return null;
    }

    if (state.value!.isEmpty) {
      return null;
    }

    return state.value?.reduce(
        (value, element) => value.value < element.value ? value : element);
  }

  DateTimeRange get dateTimeRange => duration.dateTimeRange;

  @override
  Future<List<DeviceData>> build(DeviceHistoryDataRequest arg) async {
    var active = true;
    StreamSubscription<List<DeviceData>>? subscription;
    ref.onDispose(() {
      active = false;
      subscription?.cancel();
    });

    // Starting a download changes other providers. Let Riverpod finish this
    // provider's synchronous initialization before requesting history.
    await Future<void>.value();
    if (!active) return [];

    final endDate =
        dateTimeRange.end.isToday ? DateTime.now().endOfDay : dateTimeRange.end;

    // First, try to get data from the local database
    final query = _isarService.deviceDatas
        .where()
        .deviceIdEqualTo(deviceId)
        .dateTimeBetween(dateTimeRange.start, endDate)
        .typeEqualTo(DeviceDataType.co2.index)
        .valueGreaterThan(0)
        .sortByDateTime();
    subscription = query.watch().listen((event) {
      if (active) state = AsyncData(event);
    }, onError: (Object error, StackTrace stack) {
      if (active) state = AsyncError(error, stack);
    });

    return query.findAll();
  }
}
