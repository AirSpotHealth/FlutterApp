import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:airspothealth/core/providers/device_settings_provider.dart';
import 'package:airspothealth/features/device_graph/models/zone_analysis_data.dart';
import 'package:airspothealth/features/device_graph/providers/device_historical_data_provider.dart';
import 'package:airspothealth/features/device_graph/providers/graph_range_provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'zone_analysis_provider.g.dart';

/// Provider that calculates zone analysis for device data
@riverpod
ZoneAnalysisResult zoneAnalysis(Ref ref, String deviceId) {
  final duration = ref.watch(graphDurationProvider);
  final readings = ref.watch(
      deviceHistoricalDataProvider(DeviceHistoryDataRequest(deviceId, duration))
          .select((data) => data.value));
  final thresholds = ref.watch(deviceSettingsProvider(deviceId)
      .select((settings) => settings.thresholds));
  return ZoneAnalysisResult.fromReadings(readings ?? const [], thresholds);
}
