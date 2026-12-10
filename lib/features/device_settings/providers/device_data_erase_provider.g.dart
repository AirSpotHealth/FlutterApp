// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'device_data_erase_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(DeviceDataEraseNotifier)
final deviceDataEraseProvider = DeviceDataEraseNotifierFamily._();

final class DeviceDataEraseNotifierProvider extends $NotifierProvider<
    DeviceDataEraseNotifier, AsyncProgressValue<dynamic>> {
  DeviceDataEraseNotifierProvider._(
      {required DeviceDataEraseNotifierFamily super.from,
      required String super.argument})
      : super(
          retry: null,
          name: r'deviceDataEraseProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$deviceDataEraseNotifierHash();

  @override
  String toString() {
    return r'deviceDataEraseProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  DeviceDataEraseNotifier create() => DeviceDataEraseNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncProgressValue<dynamic> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncProgressValue<dynamic>>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is DeviceDataEraseNotifierProvider &&
        other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$deviceDataEraseNotifierHash() =>
    r'9f351f3b28c0c43a8992f2216146979fdc924230';

final class DeviceDataEraseNotifierFamily extends $Family
    with
        $ClassFamilyOverride<
            DeviceDataEraseNotifier,
            AsyncProgressValue<dynamic>,
            AsyncProgressValue<dynamic>,
            AsyncProgressValue<dynamic>,
            String> {
  DeviceDataEraseNotifierFamily._()
      : super(
          retry: null,
          name: r'deviceDataEraseProvider',
          dependencies: null,
          $allTransitiveDependencies: null,
          isAutoDispose: false,
        );

  DeviceDataEraseNotifierProvider call(
    String arg,
  ) =>
      DeviceDataEraseNotifierProvider._(argument: arg, from: this);

  @override
  String toString() => r'deviceDataEraseProvider';
}

abstract class _$DeviceDataEraseNotifier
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
