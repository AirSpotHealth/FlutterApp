// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'device_historical_data_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(deviceHistoricalData)
final deviceHistoricalDataProvider = DeviceHistoricalDataFamily._();

final class DeviceHistoricalDataProvider extends $FunctionalProvider<
        AsyncValue<List<DeviceData>>,
        List<DeviceData>,
        Stream<List<DeviceData>>>
    with $FutureModifier<List<DeviceData>>, $StreamProvider<List<DeviceData>> {
  DeviceHistoricalDataProvider._(
      {required DeviceHistoricalDataFamily super.from,
      required DeviceHistoryDataRequest super.argument})
      : super(
          retry: null,
          name: r'deviceHistoricalDataProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$deviceHistoricalDataHash();

  @override
  String toString() {
    return r'deviceHistoricalDataProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<List<DeviceData>> $createElement(
          $ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<List<DeviceData>> create(Ref ref) {
    final argument = this.argument as DeviceHistoryDataRequest;
    return deviceHistoricalData(
      ref,
      argument,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is DeviceHistoricalDataProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$deviceHistoricalDataHash() =>
    r'615010ac7185230739b8ff9ed88cf313926b9177';

final class DeviceHistoricalDataFamily extends $Family
    with
        $FunctionalFamilyOverride<Stream<List<DeviceData>>,
            DeviceHistoryDataRequest> {
  DeviceHistoricalDataFamily._()
      : super(
          retry: null,
          name: r'deviceHistoricalDataProvider',
          dependencies: null,
          $allTransitiveDependencies: null,
          isAutoDispose: true,
        );

  DeviceHistoricalDataProvider call(
    DeviceHistoryDataRequest request,
  ) =>
      DeviceHistoricalDataProvider._(argument: request, from: this);

  @override
  String toString() => r'deviceHistoricalDataProvider';
}

@ProviderFor(deviceReadingExtrema)
final deviceReadingExtremaProvider = DeviceReadingExtremaFamily._();

final class DeviceReadingExtremaProvider extends $FunctionalProvider<
        ({
          DeviceData? max,
          DeviceData? min,
        }),
        ({
          DeviceData? max,
          DeviceData? min,
        }),
        ({
          DeviceData? max,
          DeviceData? min,
        })>
    with
        $Provider<
            ({
              DeviceData? max,
              DeviceData? min,
            })> {
  DeviceReadingExtremaProvider._(
      {required DeviceReadingExtremaFamily super.from,
      required DeviceHistoryDataRequest super.argument})
      : super(
          retry: null,
          name: r'deviceReadingExtremaProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$deviceReadingExtremaHash();

  @override
  String toString() {
    return r'deviceReadingExtremaProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<
      ({
        DeviceData? max,
        DeviceData? min,
      })> $createElement($ProviderPointer pointer) => $ProviderElement(pointer);

  @override
  ({
    DeviceData? max,
    DeviceData? min,
  }) create(Ref ref) {
    final argument = this.argument as DeviceHistoryDataRequest;
    return deviceReadingExtrema(
      ref,
      argument,
    );
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(
      ({
        DeviceData? max,
        DeviceData? min,
      }) value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<
          ({
            DeviceData? max,
            DeviceData? min,
          })>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is DeviceReadingExtremaProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$deviceReadingExtremaHash() =>
    r'be3617ec1d6170eb48c973a78dcec473ffbd5a23';

final class DeviceReadingExtremaFamily extends $Family
    with
        $FunctionalFamilyOverride<
            ({
              DeviceData? max,
              DeviceData? min,
            }),
            DeviceHistoryDataRequest> {
  DeviceReadingExtremaFamily._()
      : super(
          retry: null,
          name: r'deviceReadingExtremaProvider',
          dependencies: null,
          $allTransitiveDependencies: null,
          isAutoDispose: true,
        );

  DeviceReadingExtremaProvider call(
    DeviceHistoryDataRequest request,
  ) =>
      DeviceReadingExtremaProvider._(argument: request, from: this);

  @override
  String toString() => r'deviceReadingExtremaProvider';
}
