// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sensor_error_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Provider for tracking sensor error state per device
/// Returns null when no error, SensorErrorState when sensor has failed

@ProviderFor(SensorErrorNotifier)
final sensorErrorProvider = SensorErrorNotifierFamily._();

/// Provider for tracking sensor error state per device
/// Returns null when no error, SensorErrorState when sensor has failed
final class SensorErrorNotifierProvider
    extends $NotifierProvider<SensorErrorNotifier, SensorErrorState?> {
  /// Provider for tracking sensor error state per device
  /// Returns null when no error, SensorErrorState when sensor has failed
  SensorErrorNotifierProvider._(
      {required SensorErrorNotifierFamily super.from,
      required String super.argument})
      : super(
          retry: null,
          name: r'sensorErrorProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$sensorErrorNotifierHash();

  @override
  String toString() {
    return r'sensorErrorProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  SensorErrorNotifier create() => SensorErrorNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SensorErrorState? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SensorErrorState?>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is SensorErrorNotifierProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$sensorErrorNotifierHash() =>
    r'20d0c880a4eabd4c3bb2082b8f395cd4c111407f';

/// Provider for tracking sensor error state per device
/// Returns null when no error, SensorErrorState when sensor has failed

final class SensorErrorNotifierFamily extends $Family
    with
        $ClassFamilyOverride<SensorErrorNotifier, SensorErrorState?,
            SensorErrorState?, SensorErrorState?, String> {
  SensorErrorNotifierFamily._()
      : super(
          retry: null,
          name: r'sensorErrorProvider',
          dependencies: null,
          $allTransitiveDependencies: null,
          isAutoDispose: false,
        );

  /// Provider for tracking sensor error state per device
  /// Returns null when no error, SensorErrorState when sensor has failed

  SensorErrorNotifierProvider call(
    String arg,
  ) =>
      SensorErrorNotifierProvider._(argument: arg, from: this);

  @override
  String toString() => r'sensorErrorProvider';
}

/// Provider for tracking sensor error state per device
/// Returns null when no error, SensorErrorState when sensor has failed

abstract class _$SensorErrorNotifier extends $Notifier<SensorErrorState?> {
  late final _$args = ref.$arg as String;
  String get arg => _$args;

  SensorErrorState? build(
    String arg,
  );
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<SensorErrorState?, SensorErrorState?>;
    final element = ref.element as $ClassProviderElement<
        AnyNotifier<SensorErrorState?, SensorErrorState?>,
        SensorErrorState?,
        Object?,
        Object?>;
    return element.handleCreate(
        ref,
        () => build(
              _$args,
            ));
  }
}
