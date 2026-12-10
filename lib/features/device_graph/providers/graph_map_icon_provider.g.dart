// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'graph_map_icon_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(graphMapIcon)
final graphMapIconProvider = GraphMapIconProvider._();

final class GraphMapIconProvider
    extends $FunctionalProvider<AsyncValue<String?>, String?, FutureOr<String?>>
    with $FutureModifier<String?>, $FutureProvider<String?> {
  GraphMapIconProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'graphMapIconProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$graphMapIconHash();

  @$internal
  @override
  $FutureProviderElement<String?> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<String?> create(Ref ref) {
    return graphMapIcon(ref);
  }
}

String _$graphMapIconHash() => r'ffe03e807ed218149e4819ec57c523690eaf7729';
