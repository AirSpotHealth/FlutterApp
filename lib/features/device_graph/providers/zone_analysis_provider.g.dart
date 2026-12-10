// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'zone_analysis_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Provider that calculates zone analysis for device data

@ProviderFor(zoneAnalysis)
final zoneAnalysisProvider = ZoneAnalysisFamily._();

/// Provider that calculates zone analysis for device data

final class ZoneAnalysisProvider extends $FunctionalProvider<ZoneAnalysisResult,
    ZoneAnalysisResult, ZoneAnalysisResult> with $Provider<ZoneAnalysisResult> {
  /// Provider that calculates zone analysis for device data
  ZoneAnalysisProvider._(
      {required ZoneAnalysisFamily super.from, required String super.argument})
      : super(
          retry: null,
          name: r'zoneAnalysisProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$zoneAnalysisHash();

  @override
  String toString() {
    return r'zoneAnalysisProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<ZoneAnalysisResult> $createElement(
          $ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ZoneAnalysisResult create(Ref ref) {
    final argument = this.argument as String;
    return zoneAnalysis(
      ref,
      argument,
    );
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ZoneAnalysisResult value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ZoneAnalysisResult>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is ZoneAnalysisProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$zoneAnalysisHash() => r'd25261962a29000db885637447b41b5160aa9329';

/// Provider that calculates zone analysis for device data

final class ZoneAnalysisFamily extends $Family
    with $FunctionalFamilyOverride<ZoneAnalysisResult, String> {
  ZoneAnalysisFamily._()
      : super(
          retry: null,
          name: r'zoneAnalysisProvider',
          dependencies: null,
          $allTransitiveDependencies: null,
          isAutoDispose: false,
        );

  /// Provider that calculates zone analysis for device data

  ZoneAnalysisProvider call(
    String deviceId,
  ) =>
      ZoneAnalysisProvider._(argument: deviceId, from: this);

  @override
  String toString() => r'zoneAnalysisProvider';
}
