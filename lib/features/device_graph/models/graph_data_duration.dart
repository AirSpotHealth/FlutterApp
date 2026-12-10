import 'package:airspothealth/core/utils/extensions.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

enum GraphRangePreset { today, yesterday, lastSevenDays }

class GraphDataDuration {
  const GraphDataDuration._(this.dateTimeRange, this.preset);
  const GraphDataDuration.custom(this.dateTimeRange) : preset = null;

  final DateTimeRange dateTimeRange;
  final GraphRangePreset? preset;

  static GraphDataDuration get today =>
      forPreset(GraphRangePreset.today, DateTime.now());
  static GraphDataDuration get yesterday =>
      forPreset(GraphRangePreset.yesterday, DateTime.now());

  static GraphDataDuration forPreset(GraphRangePreset preset, DateTime now) {
    final range = switch (preset) {
      GraphRangePreset.today => DateTimeRange(start: now.startOfDay, end: now),
      GraphRangePreset.yesterday => DateTimeRange(
          start: DateTime(now.year, now.month, now.day - 1),
          end: DateTime(now.year, now.month, now.day - 1, 23, 59, 59)),
      GraphRangePreset.lastSevenDays => DateTimeRange(
          start: DateTime(now.year, now.month, now.day - 7), end: now),
    };
    return GraphDataDuration._(range, preset);
  }

  static GraphDataDuration pickedDays(DateTimeRange dates, DateTime now) =>
      GraphDataDuration.custom(DateTimeRange(
          start: dates.start.startOfDay,
          end: dates.end.isSameDay(now)
              ? now
              : DateTime(
                  dates.end.year, dates.end.month, dates.end.day, 23, 59, 59)));

  String formatDates(DateFormat format) {
    final start = format.format(dateTimeRange.start);
    return dateTimeRange.start.isSameDay(dateTimeRange.end)
        ? start
        : '$start - ${format.format(dateTimeRange.end)}';
  }

  String get durationString => switch (preset) {
        GraphRangePreset.today => 'Today',
        GraphRangePreset.yesterday => 'Yesterday',
        _ => formatDates(DateFormat.yMMMd()),
      };

  @override
  bool operator ==(Object other) =>
      other is GraphDataDuration &&
      other.preset == preset &&
      other.dateTimeRange == dateTimeRange;

  @override
  int get hashCode => Object.hash(dateTimeRange, preset);
}
