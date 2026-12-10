// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cloud_sync_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Provider for managing the Cloud Sync state.

@ProviderFor(CloudSyncNotifier)
final cloudSyncProvider = CloudSyncNotifierFamily._();

/// Provider for managing the Cloud Sync state.
final class CloudSyncNotifierProvider
    extends $NotifierProvider<CloudSyncNotifier, CloudSyncState> {
  /// Provider for managing the Cloud Sync state.
  CloudSyncNotifierProvider._(
      {required CloudSyncNotifierFamily super.from,
      required String super.argument})
      : super(
          retry: null,
          name: r'cloudSyncProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$cloudSyncNotifierHash();

  @override
  String toString() {
    return r'cloudSyncProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  CloudSyncNotifier create() => CloudSyncNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(CloudSyncState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<CloudSyncState>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is CloudSyncNotifierProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$cloudSyncNotifierHash() => r'ea471898befc28585332fb07c5ad2a495ad4ec8d';

/// Provider for managing the Cloud Sync state.

final class CloudSyncNotifierFamily extends $Family
    with
        $ClassFamilyOverride<CloudSyncNotifier, CloudSyncState, CloudSyncState,
            CloudSyncState, String> {
  CloudSyncNotifierFamily._()
      : super(
          retry: null,
          name: r'cloudSyncProvider',
          dependencies: null,
          $allTransitiveDependencies: null,
          isAutoDispose: true,
        );

  /// Provider for managing the Cloud Sync state.

  CloudSyncNotifierProvider call(
    String arg,
  ) =>
      CloudSyncNotifierProvider._(argument: arg, from: this);

  @override
  String toString() => r'cloudSyncProvider';
}

/// Provider for managing the Cloud Sync state.

abstract class _$CloudSyncNotifier extends $Notifier<CloudSyncState> {
  late final _$args = ref.$arg as String;
  String get arg => _$args;

  CloudSyncState build(
    String arg,
  );
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<CloudSyncState, CloudSyncState>;
    final element = ref.element as $ClassProviderElement<
        AnyNotifier<CloudSyncState, CloudSyncState>,
        CloudSyncState,
        Object?,
        Object?>;
    return element.handleCreate(
        ref,
        () => build(
              _$args,
            ));
  }
}
