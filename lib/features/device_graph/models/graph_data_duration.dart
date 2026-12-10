import 'package:airspothealth/core/utils/extensions.dart';
import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

class GraphDataDuration {
  final DateTimeRange dateTimeRange;
  final String name;

  const GraphDataDuration._(this.dateTimeRange, this.name);

  factory GraphDataDuration.custom(DateTimeRange range) {
    return GraphDataDuration._(range, 'custom');
  }

  static GraphDataDuration get today {
    final now = DateTime.now();
    final start = DateTime(now.year, now.month, now.day);
    return GraphDataDuration._(DateTimeRange(start: start, end: now), 'today');
  }

  static GraphDataDuration get yesterday {
    final yesterday = DateTime.now().subtract(Duration(days: 1));
    final start = DateTime(yesterday.year, yesterday.month, yesterday.day);
    final end =
        DateTime(yesterday.year, yesterday.month, yesterday.day, 23, 59, 59);
    return GraphDataDuration._(
        DateTimeRange(start: start, end: end), 'yesterday');
  }

  // copy with new date time range
  GraphDataDuration copyWith({DateTimeRange? dateTimeRange, String? name}) {
    return GraphDataDuration._(
        dateTimeRange ?? this.dateTimeRange, name ?? this.name);
  }

  @override
  String toString() {
    return 'GraphDataDuration(dateTimeRange: $dateTimeRange, name: $name)';
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is GraphDataDuration &&
          runtimeType == other.runtimeType &&
          dateTimeRange == other.dateTimeRange;

  @override
  int get hashCode => dateTimeRange.hashCode;

  String get durationString {
    switch (name) {
      case 'today':
        return 'Today';
      case 'yesterday':
        return 'Yesterday';
      case 'custom':
        {
          if (dateTimeRange.start.isSameDay(dateTimeRange.end)) {
            return DateFormat.yMMMd().format(dateTimeRange.start);
          }

          return '${DateFormat.yMMMd().format(dateTimeRange.start)} - ${DateFormat.yMMMd().format(dateTimeRange.end)}';
        }
      default:
        return name;
    }
  }
}
