// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ble_device_version_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(bleDeviceVersion)
final bleDeviceVersionProvider = BleDeviceVersionFamily._();

final class BleDeviceVersionProvider
    extends $FunctionalProvider<String?, String?, String?>
    with $Provider<String?> {
  BleDeviceVersionProvider._(
      {required BleDeviceVersionFamily super.from,
      required String super.argument})
      : super(
          retry: null,
          name: r'bleDeviceVersionProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$bleDeviceVersionHash();

  @override
  String toString() {
    return r'bleDeviceVersionProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<String?> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  String? create(Ref ref) {
    final argument = this.argument as String;
    return bleDeviceVersion(
      ref,
      argument,
    );
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(String? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<String?>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is BleDeviceVersionProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$bleDeviceVersionHash() => r'1eb989ae436302882b20bf1264cd7a196e4293df';

final class BleDeviceVersionFamily extends $Family
    with $FunctionalFamilyOverride<String?, String> {
  BleDeviceVersionFamily._()
      : super(
          retry: null,
          name: r'bleDeviceVersionProvider',
          dependencies: null,
          $allTransitiveDependencies: null,
          isAutoDispose: true,
        );

  BleDeviceVersionProvider call(
    String deviceId,
  ) =>
      BleDeviceVersionProvider._(argument: deviceId, from: this);

  @override
  String toString() => r'bleDeviceVersionProvider';
}
