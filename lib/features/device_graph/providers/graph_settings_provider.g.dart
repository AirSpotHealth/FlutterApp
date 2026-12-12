// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'graph_settings_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(GraphSettingsNotifier)
final graphSettingsProvider = GraphSettingsNotifierProvider._();

final class GraphSettingsNotifierProvider
    extends $NotifierProvider<GraphSettingsNotifier, GraphSettings> {
  GraphSettingsNotifierProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'graphSettingsProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$graphSettingsNotifierHash();

  @$internal
  @override
  GraphSettingsNotifier create() => GraphSettingsNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(GraphSettings value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<GraphSettings>(value),
    );
  }
}

String _$graphSettingsNotifierHash() =>
    r'c3770c2b6c6aa57b0ca8e47f7219f89d8e1060d3';

abstract class _$GraphSettingsNotifier extends $Notifier<GraphSettings> {
  GraphSettings build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<GraphSettings, GraphSettings>;
    final element = ref.element as $ClassProviderElement<
        AnyNotifier<GraphSettings, GraphSettings>,
        GraphSettings,
        Object?,
        Object?>;
    return element.handleCreate(ref, build);
  }
}
