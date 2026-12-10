// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'device_variant_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(DeviceVariantNotifier)
final deviceVariantProvider = DeviceVariantNotifierFamily._();

final class DeviceVariantNotifierProvider extends $NotifierProvider<
    DeviceVariantNotifier, AsyncProgressValue<DeviceVariant>> {
  DeviceVariantNotifierProvider._(
      {required DeviceVariantNotifierFamily super.from,
      required String super.argument})
      : super(
          retry: null,
          name: r'deviceVariantProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$deviceVariantNotifierHash();

  @override
  String toString() {
    return r'deviceVariantProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  DeviceVariantNotifier create() => DeviceVariantNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncProgressValue<DeviceVariant> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride:
          $SyncValueProvider<AsyncProgressValue<DeviceVariant>>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is DeviceVariantNotifierProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$deviceVariantNotifierHash() =>
    r'cd86f60d609f6ec284505ee98c9a2aa7d4a072d6';

final class DeviceVariantNotifierFamily extends $Family
    with
        $ClassFamilyOverride<
            DeviceVariantNotifier,
            AsyncProgressValue<DeviceVariant>,
            AsyncProgressValue<DeviceVariant>,
            AsyncProgressValue<DeviceVariant>,
            String> {
  DeviceVariantNotifierFamily._()
      : super(
          retry: null,
          name: r'deviceVariantProvider',
          dependencies: null,
          $allTransitiveDependencies: null,
          isAutoDispose: false,
        );

  DeviceVariantNotifierProvider call(
    String deviceId,
  ) =>
      DeviceVariantNotifierProvider._(argument: deviceId, from: this);

  @override
  String toString() => r'deviceVariantProvider';
}

abstract class _$DeviceVariantNotifier
    extends $Notifier<AsyncProgressValue<DeviceVariant>> {
  late final _$args = ref.$arg as String;
  String get deviceId => _$args;

  AsyncProgressValue<DeviceVariant> build(
    String deviceId,
  );
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncProgressValue<DeviceVariant>,
        AsyncProgressValue<DeviceVariant>>;
    final element = ref.element as $ClassProviderElement<
        AnyNotifier<AsyncProgressValue<DeviceVariant>,
            AsyncProgressValue<DeviceVariant>>,
        AsyncProgressValue<DeviceVariant>,
        Object?,
        Object?>;
    return element.handleCreate(
        ref,
        () => build(
              _$args,
            ));
  }
}
