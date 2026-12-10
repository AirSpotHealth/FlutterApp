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
    DeviceASCDataNotifierNotifier, AsyncProgressValue<AscData>> {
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
  Override overrideWithValue(AsyncProgressValue<AscData> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncProgressValue<AscData>>(value),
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
    r'e3b22f909b28275c0df1bb7ee87a38f8ce971058';

final class DeviceASCDataNotifierNotifierFamily extends $Family
    with
        $ClassFamilyOverride<
            DeviceASCDataNotifierNotifier,
            AsyncProgressValue<AscData>,
            AsyncProgressValue<AscData>,
            AsyncProgressValue<AscData>,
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
    extends $Notifier<AsyncProgressValue<AscData>> {
  late final _$args = ref.$arg as String;
  String get arg => _$args;

  AsyncProgressValue<AscData> build(
    String arg,
  );
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref
        as $Ref<AsyncProgressValue<AscData>, AsyncProgressValue<AscData>>;
    final element = ref.element as $ClassProviderElement<
        AnyNotifier<AsyncProgressValue<AscData>, AsyncProgressValue<AscData>>,
        AsyncProgressValue<AscData>,
        Object?,
        Object?>;
    return element.handleCreate(
        ref,
        () => build(
              _$args,
            ));
  }
}
