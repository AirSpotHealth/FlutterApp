// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'history_coverage_service.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(historyCoverageService)
final historyCoverageServiceProvider = HistoryCoverageServiceProvider._();

final class HistoryCoverageServiceProvider extends $FunctionalProvider<
    HistoryCoverageService,
    HistoryCoverageService,
    HistoryCoverageService> with $Provider<HistoryCoverageService> {
  HistoryCoverageServiceProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'historyCoverageServiceProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$historyCoverageServiceHash();

  @$internal
  @override
  $ProviderElement<HistoryCoverageService> $createElement(
          $ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  HistoryCoverageService create(Ref ref) {
    return historyCoverageService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(HistoryCoverageService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<HistoryCoverageService>(value),
    );
  }
}

String _$historyCoverageServiceHash() =>
    r'eb74e0e46c22bd84e7f718311471e4604c1e1909';
