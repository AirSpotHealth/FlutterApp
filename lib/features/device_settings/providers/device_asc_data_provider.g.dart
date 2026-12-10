// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'device_asc_data_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(DeviceASCDataNotifierNotifier)
final deviceASCDataProvider = DeviceASCDataNotifierNotifierFamily._();

final class DeviceASCDataNotifierNotifierProvider extends $NotifierProvider<
    DeviceASCDataNotifierNotifier, AsyncProgressValue<dynamic>> {
  DeviceASCDataNotifierNotifierProvider._(
      {required DeviceASCDataNotifierNotifierFamily super.from,
      required String super.argument})
      : super(
          retry: null,
          name: r'deviceASCDataProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$deviceASCDataNotifierNotifierHash();

  @override
  String toString() {
    return r'deviceASCDataProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  DeviceASCDataNotifierNotifier create() => DeviceASCDataNotifierNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncProgressValue<dynamic> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncProgressValue<dynamic>>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is DeviceASCDataNotifierNotifierProvider &&
        other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$deviceASCDataNotifierNotifierHash() =>
    r'649b80c0f7274475f549ed603d54cb1f36564f00';

final class DeviceASCDataNotifierNotifierFamily extends $Family
    with
        $ClassFamilyOverride<
            DeviceASCDataNotifierNotifier,
            AsyncProgressValue<dynamic>,
            AsyncProgressValue<dynamic>,
            AsyncProgressValue<dynamic>,
            String> {
  DeviceASCDataNotifierNotifierFamily._()
      : super(
          retry: null,
          name: r'deviceASCDataProvider',
          dependencies: null,
          $allTransitiveDependencies: null,
          isAutoDispose: true,
        );

  DeviceASCDataNotifierNotifierProvider call(
    String arg,
  ) =>
      DeviceASCDataNotifierNotifierProvider._(argument: arg, from: this);

  @override
  String toString() => r'deviceASCDataProvider';
}

abstract class _$DeviceASCDataNotifierNotifier
    extends $Notifier<AsyncProgressValue<dynamic>> {
  late final _$args = ref.$arg as String;
  String get arg => _$args;

  AsyncProgressValue<dynamic> build(
    String arg,
  );
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref
        as $Ref<AsyncProgressValue<dynamic>, AsyncProgressValue<dynamic>>;
    final element = ref.element as $ClassProviderElement<
        AnyNotifier<AsyncProgressValue<dynamic>, AsyncProgressValue<dynamic>>,
        AsyncProgressValue<dynamic>,
        Object?,
        Object?>;
    return element.handleCreate(
        ref,
        () => build(
              _$args,
            ));
  }
}
