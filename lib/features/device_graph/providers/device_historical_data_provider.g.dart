// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'device_historical_data_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(DeviceHistoricalDataNotifier)
final deviceHistoricalDataProvider = DeviceHistoricalDataNotifierFamily._();

final class DeviceHistoricalDataNotifierProvider extends $AsyncNotifierProvider<
    DeviceHistoricalDataNotifier, List<DeviceData>> {
  DeviceHistoricalDataNotifierProvider._(
      {required DeviceHistoricalDataNotifierFamily super.from,
      required DeviceHistoryDataRequest super.argument})
      : super(
          retry: null,
          name: r'deviceHistoricalDataProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$deviceHistoricalDataNotifierHash();

  @override
  String toString() {
    return r'deviceHistoricalDataProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  DeviceHistoricalDataNotifier create() => DeviceHistoricalDataNotifier();

  @override
  bool operator ==(Object other) {
    return other is DeviceHistoricalDataNotifierProvider &&
        other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$deviceHistoricalDataNotifierHash() =>
    r'f6ad9f580be209702f2a44b4c17aa71b0274c476';

final class DeviceHistoricalDataNotifierFamily extends $Family
    with
        $ClassFamilyOverride<
            DeviceHistoricalDataNotifier,
            AsyncValue<List<DeviceData>>,
            List<DeviceData>,
            FutureOr<List<DeviceData>>,
            DeviceHistoryDataRequest> {
  DeviceHistoricalDataNotifierFamily._()
      : super(
          retry: null,
          name: r'deviceHistoricalDataProvider',
          dependencies: null,
          $allTransitiveDependencies: null,
          isAutoDispose: true,
        );

  DeviceHistoricalDataNotifierProvider call(
    DeviceHistoryDataRequest arg,
  ) =>
      DeviceHistoricalDataNotifierProvider._(argument: arg, from: this);

  @override
  String toString() => r'deviceHistoricalDataProvider';
}

abstract class _$DeviceHistoricalDataNotifier
    extends $AsyncNotifier<List<DeviceData>> {
  late final _$args = ref.$arg as DeviceHistoryDataRequest;
  DeviceHistoryDataRequest get arg => _$args;

  FutureOr<List<DeviceData>> build(
    DeviceHistoryDataRequest arg,
  );
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref as $Ref<AsyncValue<List<DeviceData>>, List<DeviceData>>;
    final element = ref.element as $ClassProviderElement<
        AnyNotifier<AsyncValue<List<DeviceData>>, List<DeviceData>>,
        AsyncValue<List<DeviceData>>,
        Object?,
        Object?>;
    return element.handleCreate(
        ref,
        () => build(
              _$args,
            ));
  }
}
