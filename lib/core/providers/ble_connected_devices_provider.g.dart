// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ble_connected_devices_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(BleConnectedDevicesNotifier)
final bleConnectedDevicesProvider = BleConnectedDevicesNotifierProvider._();

final class BleConnectedDevicesNotifierProvider extends $NotifierProvider<
    BleConnectedDevicesNotifier, List<BluetoothDevice>> {
  BleConnectedDevicesNotifierProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'bleConnectedDevicesProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$bleConnectedDevicesNotifierHash();

  @$internal
  @override
  BleConnectedDevicesNotifier create() => BleConnectedDevicesNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<BluetoothDevice> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<BluetoothDevice>>(value),
    );
  }
}

String _$bleConnectedDevicesNotifierHash() =>
    r'f0c29adbbd1d927e6713a1f2778f8c222029d794';

abstract class _$BleConnectedDevicesNotifier
    extends $Notifier<List<BluetoothDevice>> {
  List<BluetoothDevice> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<List<BluetoothDevice>, List<BluetoothDevice>>;
    final element = ref.element as $ClassProviderElement<
        AnyNotifier<List<BluetoothDevice>, List<BluetoothDevice>>,
        List<BluetoothDevice>,
        Object?,
        Object?>;
    return element.handleCreate(ref, build);
  }
}
