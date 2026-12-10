// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'latest_device_data_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Provider that returns the latest DeviceData entry for a device
/// This includes CO2, temperature, and humidity when available

@ProviderFor(latestDeviceData)
final latestDeviceDataProvider = LatestDeviceDataFamily._();

/// Provider that returns the latest DeviceData entry for a device
/// This includes CO2, temperature, and humidity when available

final class LatestDeviceDataProvider
    extends $FunctionalProvider<DeviceData?, DeviceData?, DeviceData?>
    with $Provider<DeviceData?> {
  /// Provider that returns the latest DeviceData entry for a device
  /// This includes CO2, temperature, and humidity when available
  LatestDeviceDataProvider._(
      {required LatestDeviceDataFamily super.from,
      required String super.argument})
      : super(
          retry: null,
          name: r'latestDeviceDataProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$latestDeviceDataHash();

  @override
  String toString() {
    return r'latestDeviceDataProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<DeviceData?> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  DeviceData? create(Ref ref) {
    final argument = this.argument as String;
    return latestDeviceData(
      ref,
      argument,
    );
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DeviceData? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DeviceData?>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is LatestDeviceDataProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$latestDeviceDataHash() => r'a849c374af6576480060c86a8a10683faa4db27c';

/// Provider that returns the latest DeviceData entry for a device
/// This includes CO2, temperature, and humidity when available

final class LatestDeviceDataFamily extends $Family
    with $FunctionalFamilyOverride<DeviceData?, String> {
  LatestDeviceDataFamily._()
      : super(
          retry: null,
          name: r'latestDeviceDataProvider',
          dependencies: null,
          $allTransitiveDependencies: null,
          isAutoDispose: false,
        );

  /// Provider that returns the latest DeviceData entry for a device
  /// This includes CO2, temperature, and humidity when available

  LatestDeviceDataProvider call(
    String deviceId,
  ) =>
      LatestDeviceDataProvider._(argument: deviceId, from: this);

  @override
  String toString() => r'latestDeviceDataProvider';
}
