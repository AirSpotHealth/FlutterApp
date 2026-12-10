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
    DeviceDataDownloadNotifier, AsyncProgressValue<dynamic>> {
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
  Override overrideWithValue(AsyncProgressValue<dynamic> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncProgressValue<dynamic>>(value),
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
    r'89ec465a9256257f2f8c26eb13af297e45309779';

final class DeviceDataDownloadNotifierFamily extends $Family
    with
        $ClassFamilyOverride<
            DeviceDataDownloadNotifier,
            AsyncProgressValue<dynamic>,
            AsyncProgressValue<dynamic>,
            AsyncProgressValue<dynamic>,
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
