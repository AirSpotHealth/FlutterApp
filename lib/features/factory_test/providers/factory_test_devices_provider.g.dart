// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'factory_test_devices_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(FactoryTestDevicesNotifier)
final factoryTestDevicesProvider = FactoryTestDevicesNotifierProvider._();

final class FactoryTestDevicesNotifierProvider extends $NotifierProvider<
    FactoryTestDevicesNotifier, FactoryTestDevicesState> {
  FactoryTestDevicesNotifierProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'factoryTestDevicesProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$factoryTestDevicesNotifierHash();

  @$internal
  @override
  FactoryTestDevicesNotifier create() => FactoryTestDevicesNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(FactoryTestDevicesState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<FactoryTestDevicesState>(value),
    );
  }
}

String _$factoryTestDevicesNotifierHash() =>
    r'e4c9e542205c37e3d68ee7815e867217a6e2960c';

abstract class _$FactoryTestDevicesNotifier
    extends $Notifier<FactoryTestDevicesState> {
  FactoryTestDevicesState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref as $Ref<FactoryTestDevicesState, FactoryTestDevicesState>;
    final element = ref.element as $ClassProviderElement<
        AnyNotifier<FactoryTestDevicesState, FactoryTestDevicesState>,
        FactoryTestDevicesState,
        Object?,
        Object?>;
    return element.handleCreate(ref, build);
  }
}
