import 'package:airspothealth/core/utils/extensions.dart';
import 'package:airspothealth/features/device_graph/models/graph_data_duration.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'graph_range_provider.g.dart';

@Riverpod(name: 'graphDurationProvider', keepAlive: true)
class GraphRangeNotifier extends _$GraphRangeNotifier {
  DateTime _lastSelection = DateTime.now();

  @override
  GraphDataDuration build() => GraphDataDuration.today;

  void setDuration(GraphDataDuration duration) {
    state = duration;
    _lastSelection = DateTime.now();
  }

  void validateDateTimeRange() {
    final now = DateTime.now();
    final preset = state.preset;
    if (preset == null || _lastSelection.isSameDay(now)) return;
    setDuration(GraphDataDuration.forPreset(preset, now));
  }
}
