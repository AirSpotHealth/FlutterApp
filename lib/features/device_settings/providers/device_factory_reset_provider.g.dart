// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'device_factory_reset_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(DeviceFactoryResetNotifier)
final deviceFactoryResetProvider = DeviceFactoryResetNotifierFamily._();

final class DeviceFactoryResetNotifierProvider extends $NotifierProvider<
    DeviceFactoryResetNotifier, AsyncProgressValue<bool>> {
  DeviceFactoryResetNotifierProvider._(
      {required DeviceFactoryResetNotifierFamily super.from,
      required String super.argument})
      : super(
          retry: null,
          name: r'deviceFactoryResetProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$deviceFactoryResetNotifierHash();

  @override
  String toString() {
    return r'deviceFactoryResetProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  DeviceFactoryResetNotifier create() => DeviceFactoryResetNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncProgressValue<bool> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncProgressValue<bool>>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is DeviceFactoryResetNotifierProvider &&
        other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$deviceFactoryResetNotifierHash() =>
    r'dcb4c7e77ef8893d8468e5d93825cd9c075fde3b';

final class DeviceFactoryResetNotifierFamily extends $Family
    with
        $ClassFamilyOverride<
            DeviceFactoryResetNotifier,
            AsyncProgressValue<bool>,
            AsyncProgressValue<bool>,
            AsyncProgressValue<bool>,
            String> {
  DeviceFactoryResetNotifierFamily._()
      : super(
          retry: null,
          name: r'deviceFactoryResetProvider',
          dependencies: null,
          $allTransitiveDependencies: null,
          isAutoDispose: false,
        );

  DeviceFactoryResetNotifierProvider call(
    String arg,
  ) =>
      DeviceFactoryResetNotifierProvider._(argument: arg, from: this);

  @override
  String toString() => r'deviceFactoryResetProvider';
}

abstract class _$DeviceFactoryResetNotifier
    extends $Notifier<AsyncProgressValue<bool>> {
  late final _$args = ref.$arg as String;
  String get arg => _$args;

  AsyncProgressValue<bool> build(
    String arg,
  );
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref as $Ref<AsyncProgressValue<bool>, AsyncProgressValue<bool>>;
    final element = ref.element as $ClassProviderElement<
        AnyNotifier<AsyncProgressValue<bool>, AsyncProgressValue<bool>>,
        AsyncProgressValue<bool>,
        Object?,
        Object?>;
    return element.handleCreate(
        ref,
        () => build(
              _$args,
            ));
  }
}
