import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'graph_view_mode_provider.g.dart';

enum GraphViewMode {
  graph,
  pieChart,
}

/// Provider to manage the current graph view mode (graph vs pie chart)
@Riverpod(name: 'graphViewModeProvider', keepAlive: true)
class GraphViewModeNotifier extends _$GraphViewModeNotifier {
  @override
  GraphViewMode build() => GraphViewMode.graph;

  /// Toggle between graph and pie chart view
  void toggleViewMode() {
    state = state == GraphViewMode.graph
        ? GraphViewMode.pieChart
        : GraphViewMode.graph;
  }

  /// Set the view mode explicitly
  void setViewMode(GraphViewMode mode) {
    state = mode;
  }

  /// Check if currently showing graph
  bool get isGraphMode => state == GraphViewMode.graph;

  /// Check if currently showing pie chart
  bool get isPieChartMode => state == GraphViewMode.pieChart;
}
