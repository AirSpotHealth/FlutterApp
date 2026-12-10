// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'firmware_remote_version_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Scoped by deviceId and rebuilt when service discovery corrects its model.

@ProviderFor(FirmwareRemoteVersionNotifier)
final firmwareRemoteVersionProvider = FirmwareRemoteVersionNotifierFamily._();

/// Scoped by deviceId and rebuilt when service discovery corrects its model.
final class FirmwareRemoteVersionNotifierProvider
    extends $AsyncNotifierProvider<FirmwareRemoteVersionNotifier,
        RemoteVersion?> {
  /// Scoped by deviceId and rebuilt when service discovery corrects its model.
  FirmwareRemoteVersionNotifierProvider._(
      {required FirmwareRemoteVersionNotifierFamily super.from,
      required String super.argument})
      : super(
          retry: null,
          name: r'firmwareRemoteVersionProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$firmwareRemoteVersionNotifierHash();

  @override
  String toString() {
    return r'firmwareRemoteVersionProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  FirmwareRemoteVersionNotifier create() => FirmwareRemoteVersionNotifier();

  @override
  bool operator ==(Object other) {
    return other is FirmwareRemoteVersionNotifierProvider &&
        other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$firmwareRemoteVersionNotifierHash() =>
    r'dc5ee4553bc79b516a969777f39a3a7569aaeb95';

/// Scoped by deviceId and rebuilt when service discovery corrects its model.

final class FirmwareRemoteVersionNotifierFamily extends $Family
    with
        $ClassFamilyOverride<
            FirmwareRemoteVersionNotifier,
            AsyncValue<RemoteVersion?>,
            RemoteVersion?,
            FutureOr<RemoteVersion?>,
            String> {
  FirmwareRemoteVersionNotifierFamily._()
      : super(
          retry: null,
          name: r'firmwareRemoteVersionProvider',
          dependencies: null,
          $allTransitiveDependencies: null,
          isAutoDispose: true,
        );

  /// Scoped by deviceId and rebuilt when service discovery corrects its model.

  FirmwareRemoteVersionNotifierProvider call(
    String deviceId,
  ) =>
      FirmwareRemoteVersionNotifierProvider._(argument: deviceId, from: this);

  @override
  String toString() => r'firmwareRemoteVersionProvider';
}

/// Scoped by deviceId and rebuilt when service discovery corrects its model.

abstract class _$FirmwareRemoteVersionNotifier
    extends $AsyncNotifier<RemoteVersion?> {
  late final _$args = ref.$arg as String;
  String get deviceId => _$args;

  FutureOr<RemoteVersion?> build(
    String deviceId,
  );
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<RemoteVersion?>, RemoteVersion?>;
    final element = ref.element as $ClassProviderElement<
        AnyNotifier<AsyncValue<RemoteVersion?>, RemoteVersion?>,
        AsyncValue<RemoteVersion?>,
        Object?,
        Object?>;
    return element.handleCreate(
        ref,
        () => build(
              _$args,
            ));
  }
}
