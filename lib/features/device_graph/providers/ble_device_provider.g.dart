// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ble_device_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(bleDevice)
final bleDeviceProvider = BleDeviceFamily._();

final class BleDeviceProvider
    extends $FunctionalProvider<BleDevice, BleDevice, BleDevice>
    with $Provider<BleDevice> {
  BleDeviceProvider._(
      {required BleDeviceFamily super.from, required String super.argument})
      : super(
          retry: null,
          name: r'bleDeviceProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$bleDeviceHash();

  @override
  String toString() {
    return r'bleDeviceProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<BleDevice> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  BleDevice create(Ref ref) {
    final argument = this.argument as String;
    return bleDevice(
      ref,
      argument,
    );
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(BleDevice value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<BleDevice>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is BleDeviceProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$bleDeviceHash() => r'b8e18ea07b87340ab726a4a03c8eb84f25019af1';

final class BleDeviceFamily extends $Family
    with $FunctionalFamilyOverride<BleDevice, String> {
  BleDeviceFamily._()
      : super(
          retry: null,
          name: r'bleDeviceProvider',
          dependencies: null,
          $allTransitiveDependencies: null,
          isAutoDispose: false,
        );

  BleDeviceProvider call(
    String deviceId,
  ) =>
      BleDeviceProvider._(argument: deviceId, from: this);

  @override
  String toString() => r'bleDeviceProvider';
}
