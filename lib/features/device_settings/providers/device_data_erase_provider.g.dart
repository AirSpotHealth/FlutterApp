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
    DeviceDataEraseNotifier, AsyncProgressValue<bool>> {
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
  Override overrideWithValue(AsyncProgressValue<bool> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncProgressValue<bool>>(value),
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
    r'64c318f2917625af469c851bcf6ba10cc0e99306';

final class DeviceDataEraseNotifierFamily extends $Family
    with
        $ClassFamilyOverride<DeviceDataEraseNotifier, AsyncProgressValue<bool>,
            AsyncProgressValue<bool>, AsyncProgressValue<bool>, String> {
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
