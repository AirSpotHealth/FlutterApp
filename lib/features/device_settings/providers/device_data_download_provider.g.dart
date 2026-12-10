// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'device_data_download_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(DeviceDataDownloadNotifier)
final deviceDataDownloadProvider = DeviceDataDownloadNotifierFamily._();

final class DeviceDataDownloadNotifierProvider extends $NotifierProvider<
    DeviceDataDownloadNotifier, AsyncProgressValue<bool>> {
  DeviceDataDownloadNotifierProvider._(
      {required DeviceDataDownloadNotifierFamily super.from,
      required String super.argument})
      : super(
          retry: null,
          name: r'deviceDataDownloadProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$deviceDataDownloadNotifierHash();

  @override
  String toString() {
    return r'deviceDataDownloadProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  DeviceDataDownloadNotifier create() => DeviceDataDownloadNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncProgressValue<bool> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncProgressValue<bool>>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is DeviceDataDownloadNotifierProvider &&
        other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$deviceDataDownloadNotifierHash() =>
    r'444a843ddca86320aa6a1c122705a88b6bda6501';

final class DeviceDataDownloadNotifierFamily extends $Family
    with
        $ClassFamilyOverride<
            DeviceDataDownloadNotifier,
            AsyncProgressValue<bool>,
            AsyncProgressValue<bool>,
            AsyncProgressValue<bool>,
            String> {
  DeviceDataDownloadNotifierFamily._()
      : super(
          retry: null,
          name: r'deviceDataDownloadProvider',
          dependencies: null,
          $allTransitiveDependencies: null,
          isAutoDispose: true,
        );

  DeviceDataDownloadNotifierProvider call(
    String arg,
  ) =>
      DeviceDataDownloadNotifierProvider._(argument: arg, from: this);

  @override
  String toString() => r'deviceDataDownloadProvider';
}

abstract class _$DeviceDataDownloadNotifier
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
