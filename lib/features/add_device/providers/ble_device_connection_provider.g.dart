// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ble_device_connection_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(BleDeviceConnectionNotifier)
final bleDeviceConnectionProvider = BleDeviceConnectionNotifierFamily._();

final class BleDeviceConnectionNotifierProvider
    extends $NotifierProvider<BleDeviceConnectionNotifier, BluetoothBondState> {
  BleDeviceConnectionNotifierProvider._(
      {required BleDeviceConnectionNotifierFamily super.from,
      required String super.argument})
      : super(
          retry: null,
          name: r'bleDeviceConnectionProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$bleDeviceConnectionNotifierHash();

  @override
  String toString() {
    return r'bleDeviceConnectionProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  BleDeviceConnectionNotifier create() => BleDeviceConnectionNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(BluetoothBondState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<BluetoothBondState>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is BleDeviceConnectionNotifierProvider &&
        other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$bleDeviceConnectionNotifierHash() =>
    r'5f172f204070ee10d3bf9589e8dd84519e3b8259';

final class BleDeviceConnectionNotifierFamily extends $Family
    with
        $ClassFamilyOverride<BleDeviceConnectionNotifier, BluetoothBondState,
            BluetoothBondState, BluetoothBondState, String> {
  BleDeviceConnectionNotifierFamily._()
      : super(
          retry: null,
          name: r'bleDeviceConnectionProvider',
          dependencies: null,
          $allTransitiveDependencies: null,
          isAutoDispose: false,
        );

  BleDeviceConnectionNotifierProvider call(
    String arg,
  ) =>
      BleDeviceConnectionNotifierProvider._(argument: arg, from: this);

  @override
  String toString() => r'bleDeviceConnectionProvider';
}

abstract class _$BleDeviceConnectionNotifier
    extends $Notifier<BluetoothBondState> {
  late final _$args = ref.$arg as String;
  String get arg => _$args;

  BluetoothBondState build(
    String arg,
  );
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<BluetoothBondState, BluetoothBondState>;
    final element = ref.element as $ClassProviderElement<
        AnyNotifier<BluetoothBondState, BluetoothBondState>,
        BluetoothBondState,
        Object?,
        Object?>;
    return element.handleCreate(
        ref,
        () => build(
              _$args,
            ));
  }
}
