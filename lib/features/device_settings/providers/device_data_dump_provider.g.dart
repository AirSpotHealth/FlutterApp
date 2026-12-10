// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'device_data_dump_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(DeviceDataDumpNotifier)
final deviceDataDumpProvider = DeviceDataDumpNotifierFamily._();

final class DeviceDataDumpNotifierProvider extends $NotifierProvider<
    DeviceDataDumpNotifier, AsyncProgressValue<dynamic>> {
  DeviceDataDumpNotifierProvider._(
      {required DeviceDataDumpNotifierFamily super.from,
      required String super.argument})
      : super(
          retry: null,
          name: r'deviceDataDumpProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$deviceDataDumpNotifierHash();

  @override
  String toString() {
    return r'deviceDataDumpProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  DeviceDataDumpNotifier create() => DeviceDataDumpNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncProgressValue<dynamic> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncProgressValue<dynamic>>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is DeviceDataDumpNotifierProvider &&
        other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$deviceDataDumpNotifierHash() =>
    r'5fbdd23217172ceded6bb0215df56e1766027cd4';

final class DeviceDataDumpNotifierFamily extends $Family
    with
        $ClassFamilyOverride<
            DeviceDataDumpNotifier,
            AsyncProgressValue<dynamic>,
            AsyncProgressValue<dynamic>,
            AsyncProgressValue<dynamic>,
            String> {
  DeviceDataDumpNotifierFamily._()
      : super(
          retry: null,
          name: r'deviceDataDumpProvider',
          dependencies: null,
          $allTransitiveDependencies: null,
          isAutoDispose: false,
        );

  DeviceDataDumpNotifierProvider call(
    String arg,
  ) =>
      DeviceDataDumpNotifierProvider._(argument: arg, from: this);

  @override
  String toString() => r'deviceDataDumpProvider';
}

abstract class _$DeviceDataDumpNotifier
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
