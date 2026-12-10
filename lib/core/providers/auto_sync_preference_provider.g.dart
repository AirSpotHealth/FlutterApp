// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'auto_sync_preference_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Provider that reads and writes the auto-sync preference.
/// Available only in dev mode; the saved developer preference defaults to on.

@ProviderFor(AutoSyncPreferenceNotifier)
final autoSyncPreferenceProvider = AutoSyncPreferenceNotifierProvider._();

/// Provider that reads and writes the auto-sync preference.
/// Available only in dev mode; the saved developer preference defaults to on.
final class AutoSyncPreferenceNotifierProvider
    extends $NotifierProvider<AutoSyncPreferenceNotifier, bool> {
  /// Provider that reads and writes the auto-sync preference.
  /// Available only in dev mode; the saved developer preference defaults to on.
  AutoSyncPreferenceNotifierProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'autoSyncPreferenceProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$autoSyncPreferenceNotifierHash();

  @$internal
  @override
  AutoSyncPreferenceNotifier create() => AutoSyncPreferenceNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$autoSyncPreferenceNotifierHash() =>
    r'452522620d98071251ca5da2ebfe038ebd573860';

/// Provider that reads and writes the auto-sync preference.
/// Available only in dev mode; the saved developer preference defaults to on.

abstract class _$AutoSyncPreferenceNotifier extends $Notifier<bool> {
  bool build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<bool, bool>;
    final element = ref.element as $ClassProviderElement<
        AnyNotifier<bool, bool>, bool, Object?, Object?>;
    return element.handleCreate(ref, build);
  }
}
