// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ble_device_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(savedDevice)
final savedDeviceProvider = SavedDeviceFamily._();

final class SavedDeviceProvider
    extends $FunctionalProvider<BleDevice?, BleDevice?, BleDevice?>
    with $Provider<BleDevice?> {
  SavedDeviceProvider._(
      {required SavedDeviceFamily super.from, required String super.argument})
      : super(
          retry: null,
          name: r'savedDeviceProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$savedDeviceHash();

  @override
  String toString() {
    return r'savedDeviceProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<BleDevice?> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  BleDevice? create(Ref ref) {
    final argument = this.argument as String;
    return savedDevice(
      ref,
      argument,
    );
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(BleDevice? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<BleDevice?>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is SavedDeviceProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$savedDeviceHash() => r'9d8581431e0f9739d89d0d15f9f6028d11c4c98e';

final class SavedDeviceFamily extends $Family
    with $FunctionalFamilyOverride<BleDevice?, String> {
  SavedDeviceFamily._()
      : super(
          retry: null,
          name: r'savedDeviceProvider',
          dependencies: null,
          $allTransitiveDependencies: null,
          isAutoDispose: true,
        );

  SavedDeviceProvider call(
    String deviceId,
  ) =>
      SavedDeviceProvider._(argument: deviceId, from: this);

  @override
  String toString() => r'savedDeviceProvider';
}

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

String _$bleDeviceHash() => r'f30a0b97168248bcc67c0730429801b7b6d9d287';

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
