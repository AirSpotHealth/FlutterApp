// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sensor_configuration_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(SensorConfigurationNotifier)
final sensorConfigurationProvider = SensorConfigurationNotifierFamily._();

final class SensorConfigurationNotifierProvider extends $NotifierProvider<
    SensorConfigurationNotifier, AsyncProgressValue<DeviceSensorConfigData?>> {
  SensorConfigurationNotifierProvider._(
      {required SensorConfigurationNotifierFamily super.from,
      required String super.argument})
      : super(
          retry: null,
          name: r'sensorConfigurationProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$sensorConfigurationNotifierHash();

  @override
  String toString() {
    return r'sensorConfigurationProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  SensorConfigurationNotifier create() => SensorConfigurationNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(
      AsyncProgressValue<DeviceSensorConfigData?> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride:
          $SyncValueProvider<AsyncProgressValue<DeviceSensorConfigData?>>(
              value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is SensorConfigurationNotifierProvider &&
        other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$sensorConfigurationNotifierHash() =>
    r'a9635230316994b4352ccd35f59929c3a146488b';

final class SensorConfigurationNotifierFamily extends $Family
    with
        $ClassFamilyOverride<
            SensorConfigurationNotifier,
            AsyncProgressValue<DeviceSensorConfigData?>,
            AsyncProgressValue<DeviceSensorConfigData?>,
            AsyncProgressValue<DeviceSensorConfigData?>,
            String> {
  SensorConfigurationNotifierFamily._()
      : super(
          retry: null,
          name: r'sensorConfigurationProvider',
          dependencies: null,
          $allTransitiveDependencies: null,
          isAutoDispose: false,
        );

  SensorConfigurationNotifierProvider call(
    String deviceId,
  ) =>
      SensorConfigurationNotifierProvider._(argument: deviceId, from: this);

  @override
  String toString() => r'sensorConfigurationProvider';
}

abstract class _$SensorConfigurationNotifier
    extends $Notifier<AsyncProgressValue<DeviceSensorConfigData?>> {
  late final _$args = ref.$arg as String;
  String get deviceId => _$args;

  AsyncProgressValue<DeviceSensorConfigData?> build(
    String deviceId,
  );
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncProgressValue<DeviceSensorConfigData?>,
        AsyncProgressValue<DeviceSensorConfigData?>>;
    final element = ref.element as $ClassProviderElement<
        AnyNotifier<AsyncProgressValue<DeviceSensorConfigData?>,
            AsyncProgressValue<DeviceSensorConfigData?>>,
        AsyncProgressValue<DeviceSensorConfigData?>,
        Object?,
        Object?>;
    return element.handleCreate(
        ref,
        () => build(
              _$args,
            ));
  }
}
