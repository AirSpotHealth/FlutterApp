// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'device_reset_sensor_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(sensorResetCommandSender)
final sensorResetCommandSenderProvider = SensorResetCommandSenderFamily._();

final class SensorResetCommandSenderProvider extends $FunctionalProvider<
        Future<bool> Function(List<int>),
        Future<bool> Function(List<int>),
        Future<bool> Function(List<int>)>
    with $Provider<Future<bool> Function(List<int>)> {
  SensorResetCommandSenderProvider._(
      {required SensorResetCommandSenderFamily super.from,
      required String super.argument})
      : super(
          retry: null,
          name: r'sensorResetCommandSenderProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$sensorResetCommandSenderHash();

  @override
  String toString() {
    return r'sensorResetCommandSenderProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<Future<bool> Function(List<int>)> $createElement(
          $ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  Future<bool> Function(List<int>) create(Ref ref) {
    final argument = this.argument as String;
    return sensorResetCommandSender(
      ref,
      argument,
    );
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Future<bool> Function(List<int>) value) {
    return $ProviderOverride(
      origin: this,
      providerOverride:
          $SyncValueProvider<Future<bool> Function(List<int>)>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is SensorResetCommandSenderProvider &&
        other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$sensorResetCommandSenderHash() =>
    r'2e4cd5046b5d9ff2488643dfb75775ffd039fe03';

final class SensorResetCommandSenderFamily extends $Family
    with $FunctionalFamilyOverride<Future<bool> Function(List<int>), String> {
  SensorResetCommandSenderFamily._()
      : super(
          retry: null,
          name: r'sensorResetCommandSenderProvider',
          dependencies: null,
          $allTransitiveDependencies: null,
          isAutoDispose: false,
        );

  SensorResetCommandSenderProvider call(
    String deviceId,
  ) =>
      SensorResetCommandSenderProvider._(argument: deviceId, from: this);

  @override
  String toString() => r'sensorResetCommandSenderProvider';
}

@ProviderFor(DevicerSensorResetNotifier)
final deviceSensorResetProvider = DevicerSensorResetNotifierFamily._();

final class DevicerSensorResetNotifierProvider extends $NotifierProvider<
    DevicerSensorResetNotifier, AsyncProgressValue<int>> {
  DevicerSensorResetNotifierProvider._(
      {required DevicerSensorResetNotifierFamily super.from,
      required String super.argument})
      : super(
          retry: null,
          name: r'deviceSensorResetProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$devicerSensorResetNotifierHash();

  @override
  String toString() {
    return r'deviceSensorResetProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  DevicerSensorResetNotifier create() => DevicerSensorResetNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncProgressValue<int> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncProgressValue<int>>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is DevicerSensorResetNotifierProvider &&
        other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$devicerSensorResetNotifierHash() =>
    r'f9e31120fdd962b6ef3a9a90ad2d3497ed7b8b34';

final class DevicerSensorResetNotifierFamily extends $Family
    with
        $ClassFamilyOverride<
            DevicerSensorResetNotifier,
            AsyncProgressValue<int>,
            AsyncProgressValue<int>,
            AsyncProgressValue<int>,
            String> {
  DevicerSensorResetNotifierFamily._()
      : super(
          retry: null,
          name: r'deviceSensorResetProvider',
          dependencies: null,
          $allTransitiveDependencies: null,
          isAutoDispose: false,
        );

  DevicerSensorResetNotifierProvider call(
    String arg,
  ) =>
      DevicerSensorResetNotifierProvider._(argument: arg, from: this);

  @override
  String toString() => r'deviceSensorResetProvider';
}

abstract class _$DevicerSensorResetNotifier
    extends $Notifier<AsyncProgressValue<int>> {
  late final _$args = ref.$arg as String;
  String get arg => _$args;

  AsyncProgressValue<int> build(
    String arg,
  );
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref as $Ref<AsyncProgressValue<int>, AsyncProgressValue<int>>;
    final element = ref.element as $ClassProviderElement<
        AnyNotifier<AsyncProgressValue<int>, AsyncProgressValue<int>>,
        AsyncProgressValue<int>,
        Object?,
        Object?>;
    return element.handleCreate(
        ref,
        () => build(
              _$args,
            ));
  }
}
