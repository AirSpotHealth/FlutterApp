// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'device_repository.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(deviceRepository)
final deviceRepositoryProvider = DeviceRepositoryFamily._();

final class DeviceRepositoryProvider extends $FunctionalProvider<
    DeviceRepository,
    DeviceRepository,
    DeviceRepository> with $Provider<DeviceRepository> {
  DeviceRepositoryProvider._(
      {required DeviceRepositoryFamily super.from,
      required String super.argument})
      : super(
          retry: null,
          name: r'deviceRepositoryProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$deviceRepositoryHash();

  @override
  String toString() {
    return r'deviceRepositoryProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<DeviceRepository> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  DeviceRepository create(Ref ref) {
    final argument = this.argument as String;
    return deviceRepository(
      ref,
      argument,
    );
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DeviceRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DeviceRepository>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is DeviceRepositoryProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$deviceRepositoryHash() => r'd8e5042d3177413938840a4cfa9ffc2896238694';

final class DeviceRepositoryFamily extends $Family
    with $FunctionalFamilyOverride<DeviceRepository, String> {
  DeviceRepositoryFamily._()
      : super(
          retry: null,
          name: r'deviceRepositoryProvider',
          dependencies: null,
          $allTransitiveDependencies: null,
          isAutoDispose: true,
        );

  DeviceRepositoryProvider call(
    String deviceId,
  ) =>
      DeviceRepositoryProvider._(argument: deviceId, from: this);

  @override
  String toString() => r'deviceRepositoryProvider';
}
