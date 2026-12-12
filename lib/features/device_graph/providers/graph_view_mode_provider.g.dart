// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'graph_view_mode_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Provider to manage the current graph view mode (graph vs pie chart)

@ProviderFor(GraphViewModeNotifier)
final graphViewModeProvider = GraphViewModeNotifierProvider._();

/// Provider to manage the current graph view mode (graph vs pie chart)
final class GraphViewModeNotifierProvider
    extends $NotifierProvider<GraphViewModeNotifier, GraphViewMode> {
  /// Provider to manage the current graph view mode (graph vs pie chart)
  GraphViewModeNotifierProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'graphViewModeProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$graphViewModeNotifierHash();

  @$internal
  @override
  GraphViewModeNotifier create() => GraphViewModeNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(GraphViewMode value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<GraphViewMode>(value),
    );
  }
}

String _$graphViewModeNotifierHash() =>
    r'c9b89a3dfd57b8a37ff77305e4788b169c994369';

/// Provider to manage the current graph view mode (graph vs pie chart)

abstract class _$GraphViewModeNotifier extends $Notifier<GraphViewMode> {
  GraphViewMode build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<GraphViewMode, GraphViewMode>;
    final element = ref.element as $ClassProviderElement<
        AnyNotifier<GraphViewMode, GraphViewMode>,
        GraphViewMode,
        Object?,
        Object?>;
    return element.handleCreate(ref, build);
  }
}
