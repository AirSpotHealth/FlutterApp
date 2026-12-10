// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'auto_sync_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Global provider for auto-sync. Lives for the lifetime of the app.

@ProviderFor(AutoSyncNotifier)
final autoSyncProvider = AutoSyncNotifierProvider._();

/// Global provider for auto-sync. Lives for the lifetime of the app.
final class AutoSyncNotifierProvider
    extends $NotifierProvider<AutoSyncNotifier, AutoSyncState> {
  /// Global provider for auto-sync. Lives for the lifetime of the app.
  AutoSyncNotifierProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'autoSyncProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$autoSyncNotifierHash();

  @$internal
  @override
  AutoSyncNotifier create() => AutoSyncNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AutoSyncState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AutoSyncState>(value),
    );
  }
}

String _$autoSyncNotifierHash() => r'c19ad501b3ec39194832594a6d91dac512093336';

/// Global provider for auto-sync. Lives for the lifetime of the app.

abstract class _$AutoSyncNotifier extends $Notifier<AutoSyncState> {
  AutoSyncState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AutoSyncState, AutoSyncState>;
    final element = ref.element as $ClassProviderElement<
        AnyNotifier<AutoSyncState, AutoSyncState>,
        AutoSyncState,
        Object?,
        Object?>;
    return element.handleCreate(ref, build);
  }
}

/// Convenience provider that returns the sync state for a specific device.

@ProviderFor(deviceSyncState)
final deviceSyncStateProvider = DeviceSyncStateFamily._();

/// Convenience provider that returns the sync state for a specific device.

final class DeviceSyncStateProvider extends $FunctionalProvider<DeviceSyncState,
    DeviceSyncState, DeviceSyncState> with $Provider<DeviceSyncState> {
  /// Convenience provider that returns the sync state for a specific device.
  DeviceSyncStateProvider._(
      {required DeviceSyncStateFamily super.from,
      required String super.argument})
      : super(
          retry: null,
          name: r'deviceSyncStateProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$deviceSyncStateHash();

  @override
  String toString() {
    return r'deviceSyncStateProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<DeviceSyncState> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  DeviceSyncState create(Ref ref) {
    final argument = this.argument as String;
    return deviceSyncState(
      ref,
      argument,
    );
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DeviceSyncState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DeviceSyncState>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is DeviceSyncStateProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$deviceSyncStateHash() => r'83a852a145260dfd1419ee9001e8c80ec12c35d5';

/// Convenience provider that returns the sync state for a specific device.

final class DeviceSyncStateFamily extends $Family
    with $FunctionalFamilyOverride<DeviceSyncState, String> {
  DeviceSyncStateFamily._()
      : super(
          retry: null,
          name: r'deviceSyncStateProvider',
          dependencies: null,
          $allTransitiveDependencies: null,
          isAutoDispose: false,
        );

  /// Convenience provider that returns the sync state for a specific device.

  DeviceSyncStateProvider call(
    String serialNumber,
  ) =>
      DeviceSyncStateProvider._(argument: serialNumber, from: this);

  @override
  String toString() => r'deviceSyncStateProvider';
}
