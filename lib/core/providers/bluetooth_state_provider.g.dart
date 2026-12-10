// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'bluetooth_state_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(BluetoothStateNotifier)
final bluetoothStateProvider = BluetoothStateNotifierProvider._();

final class BluetoothStateNotifierProvider
    extends $NotifierProvider<BluetoothStateNotifier, BluetoothAdapterState> {
  BluetoothStateNotifierProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'bluetoothStateProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$bluetoothStateNotifierHash();

  @$internal
  @override
  BluetoothStateNotifier create() => BluetoothStateNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(BluetoothAdapterState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<BluetoothAdapterState>(value),
    );
  }
}

String _$bluetoothStateNotifierHash() =>
    r'df0dd9a697f1ddd262771db6e088486295200f53';

abstract class _$BluetoothStateNotifier
    extends $Notifier<BluetoothAdapterState> {
  BluetoothAdapterState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<BluetoothAdapterState, BluetoothAdapterState>;
    final element = ref.element as $ClassProviderElement<
        AnyNotifier<BluetoothAdapterState, BluetoothAdapterState>,
        BluetoothAdapterState,
        Object?,
        Object?>;
    return element.handleCreate(ref, build);
  }
}
