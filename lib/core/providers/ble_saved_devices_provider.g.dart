// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ble_saved_devices_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(BleSavedDevicesNotifier)
final bleSavedDevicesProvider = BleSavedDevicesNotifierProvider._();

final class BleSavedDevicesNotifierProvider
    extends $NotifierProvider<BleSavedDevicesNotifier, List<BleDevice>> {
  BleSavedDevicesNotifierProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'bleSavedDevicesProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$bleSavedDevicesNotifierHash();

  @$internal
  @override
  BleSavedDevicesNotifier create() => BleSavedDevicesNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<BleDevice> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<BleDevice>>(value),
    );
  }
}

String _$bleSavedDevicesNotifierHash() =>
    r'a965e2a19cd1166c9ac3a62c10f99e9519b74940';

abstract class _$BleSavedDevicesNotifier extends $Notifier<List<BleDevice>> {
  List<BleDevice> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<List<BleDevice>, List<BleDevice>>;
    final element = ref.element as $ClassProviderElement<
        AnyNotifier<List<BleDevice>, List<BleDevice>>,
        List<BleDevice>,
        Object?,
        Object?>;
    return element.handleCreate(ref, build);
  }
}
