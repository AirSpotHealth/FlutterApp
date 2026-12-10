import 'package:airspothealth/core/models/zone_percentages.dart';
import 'package:airspothealth/core/models/device_data.dart';
import 'package:airspothealth/core/models/device_data_type.dart';
import 'package:airspothealth/core/models/device_settings.dart';

/// Daily zone analysis data with date
class DailyZoneAnalysisData {
  final DateTime date;
  final ZonePercentages zoneData;

  const DailyZoneAnalysisData({
    required this.date,
    required this.zoneData,
  });

  @override
  String toString() {
    return 'DailyZoneAnalysisData(date: $date, data: $zoneData)';
  }
}

class ZoneAnalysisResult {
  const ZoneAnalysisResult._(this.aggregatedData, this.dailyData);

  final ZonePercentages aggregatedData;
  final List<DailyZoneAnalysisData> dailyData;
  bool get hasData => aggregatedData.hasData;

  /// History is already scoped to the selected device and interval by Isar.
  factory ZoneAnalysisResult.fromReadings(
      Iterable<DeviceData> readings, DeviceThresholds thresholds) {
    final countsByDay = <DateTime, ZoneCounts>{};
    int? startMicros;
    var endMicros = 0;
    late ZoneCounts counts;
    for (final reading in readings) {
      if (reading.type != DeviceDataType.co2.index) continue;
      final instant = reading.dateTime.microsecondsSinceEpoch;
      // Isar returns rows in time order. Reuse the day until its local midnight,
      // while still accepting unordered imports and 23- or 25-hour days.
      if (startMicros == null ||
          instant < startMicros ||
          instant >= endMicros) {
        final local = reading.dateTime.toLocal();
        final day = DateTime(local.year, local.month, local.day);
        startMicros = day.microsecondsSinceEpoch;
        endMicros =
            DateTime(day.year, day.month, day.day + 1).microsecondsSinceEpoch;
        counts = countsByDay.putIfAbsent(day, ZoneCounts.new);
      }
      counts.add(reading.value,
          firstAmber: thresholds.greenUpperLimit,
          firstRed: thresholds.yellowUpperLimit);
    }
    final total = ZoneCounts();
    final days = countsByDay.keys.toList()..sort((a, b) => b.compareTo(a));
    final daily = <DailyZoneAnalysisData>[];
    for (final day in days) {
      final counts = countsByDay[day]!;
      total.merge(counts);
      daily.add(DailyZoneAnalysisData(date: day, zoneData: counts.summary()));
    }
    return ZoneAnalysisResult._(total.summary(), List.unmodifiable(daily));
  }
}
