// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'factory_test_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(FactoryTestNotifier)
final factoryTestProvider = FactoryTestNotifierFamily._();

final class FactoryTestNotifierProvider
    extends $NotifierProvider<FactoryTestNotifier, DeviceFactoryTestState> {
  FactoryTestNotifierProvider._(
      {required FactoryTestNotifierFamily super.from,
      required String super.argument})
      : super(
          retry: null,
          name: r'factoryTestProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$factoryTestNotifierHash();

  @override
  String toString() {
    return r'factoryTestProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  FactoryTestNotifier create() => FactoryTestNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DeviceFactoryTestState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DeviceFactoryTestState>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is FactoryTestNotifierProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$factoryTestNotifierHash() =>
    r'44a0d05ba599c6bb8d4783a2d44865881753b2b2';

final class FactoryTestNotifierFamily extends $Family
    with
        $ClassFamilyOverride<FactoryTestNotifier, DeviceFactoryTestState,
            DeviceFactoryTestState, DeviceFactoryTestState, String> {
  FactoryTestNotifierFamily._()
      : super(
          retry: null,
          name: r'factoryTestProvider',
          dependencies: null,
          $allTransitiveDependencies: null,
          isAutoDispose: false,
        );

  FactoryTestNotifierProvider call(
    String deviceId,
  ) =>
      FactoryTestNotifierProvider._(argument: deviceId, from: this);

  @override
  String toString() => r'factoryTestProvider';
}

abstract class _$FactoryTestNotifier extends $Notifier<DeviceFactoryTestState> {
  late final _$args = ref.$arg as String;
  String get deviceId => _$args;

  DeviceFactoryTestState build(
    String deviceId,
  );
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref as $Ref<DeviceFactoryTestState, DeviceFactoryTestState>;
    final element = ref.element as $ClassProviderElement<
        AnyNotifier<DeviceFactoryTestState, DeviceFactoryTestState>,
        DeviceFactoryTestState,
        Object?,
        Object?>;
    return element.handleCreate(
        ref,
        () => build(
              _$args,
            ));
  }
}
