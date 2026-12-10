// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'graph_range_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(GraphRangeNotifier)
final graphDurationProvider = GraphRangeNotifierProvider._();

final class GraphRangeNotifierProvider
    extends $NotifierProvider<GraphRangeNotifier, GraphDataDuration> {
  GraphRangeNotifierProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'graphDurationProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$graphRangeNotifierHash();

  @$internal
  @override
  GraphRangeNotifier create() => GraphRangeNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(GraphDataDuration value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<GraphDataDuration>(value),
    );
  }
}

String _$graphRangeNotifierHash() =>
    r'85eafe105a987ef76094032bd518a59bf81ad385';

abstract class _$GraphRangeNotifier extends $Notifier<GraphDataDuration> {
  GraphDataDuration build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<GraphDataDuration, GraphDataDuration>;
    final element = ref.element as $ClassProviderElement<
        AnyNotifier<GraphDataDuration, GraphDataDuration>,
        GraphDataDuration,
        Object?,
        Object?>;
    return element.handleCreate(ref, build);
  }
}
