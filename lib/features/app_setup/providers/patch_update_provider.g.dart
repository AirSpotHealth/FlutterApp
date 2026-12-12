// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'patch_update_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(shorebirdUpdater)
final shorebirdUpdaterProvider = ShorebirdUpdaterProvider._();

final class ShorebirdUpdaterProvider extends $FunctionalProvider<
    ShorebirdUpdater,
    ShorebirdUpdater,
    ShorebirdUpdater> with $Provider<ShorebirdUpdater> {
  ShorebirdUpdaterProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'shorebirdUpdaterProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$shorebirdUpdaterHash();

  @$internal
  @override
  $ProviderElement<ShorebirdUpdater> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ShorebirdUpdater create(Ref ref) {
    return shorebirdUpdater(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ShorebirdUpdater value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ShorebirdUpdater>(value),
    );
  }
}

String _$shorebirdUpdaterHash() => r'c52039d72f320e8174cb579062d516d64ba78002';

@ProviderFor(patchPreferences)
final patchPreferencesProvider = PatchPreferencesProvider._();

final class PatchPreferencesProvider extends $FunctionalProvider<
        AsyncValue<SharedPreferences>,
        SharedPreferences,
        FutureOr<SharedPreferences>>
    with
        $FutureModifier<SharedPreferences>,
        $FutureProvider<SharedPreferences> {
  PatchPreferencesProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'patchPreferencesProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$patchPreferencesHash();

  @$internal
  @override
  $FutureProviderElement<SharedPreferences> $createElement(
          $ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<SharedPreferences> create(Ref ref) {
    return patchPreferences(ref);
  }
}

String _$patchPreferencesHash() => r'c6cab9b5380d6b4f2693914cccecbefc858c0b53';

@ProviderFor(patchRelease)
final patchReleaseProvider = PatchReleaseProvider._();

final class PatchReleaseProvider
    extends $FunctionalProvider<AsyncValue<String>, String, FutureOr<String>>
    with $FutureModifier<String>, $FutureProvider<String> {
  PatchReleaseProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'patchReleaseProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$patchReleaseHash();

  @$internal
  @override
  $FutureProviderElement<String> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<String> create(Ref ref) {
    return patchRelease(ref);
  }
}

String _$patchReleaseHash() => r'17e5f48cb2e10e4cfd86aa3da06f60c89416dbb5';

@ProviderFor(PatchUpdateNotifier)
final patchUpdateProvider = PatchUpdateNotifierProvider._();

final class PatchUpdateNotifierProvider
    extends $NotifierProvider<PatchUpdateNotifier, PatchUpdateState> {
  PatchUpdateNotifierProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'patchUpdateProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$patchUpdateNotifierHash();

  @$internal
  @override
  PatchUpdateNotifier create() => PatchUpdateNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PatchUpdateState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PatchUpdateState>(value),
    );
  }
}

String _$patchUpdateNotifierHash() =>
    r'a0410f4378b2e46ae94d47fb0a7a71758f56f9ec';

abstract class _$PatchUpdateNotifier extends $Notifier<PatchUpdateState> {
  PatchUpdateState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<PatchUpdateState, PatchUpdateState>;
    final element = ref.element as $ClassProviderElement<
        AnyNotifier<PatchUpdateState, PatchUpdateState>,
        PatchUpdateState,
        Object?,
        Object?>;
    return element.handleCreate(ref, build);
  }
}
