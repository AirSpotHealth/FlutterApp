// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'dev_mode_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(DevModeNotifier)
final devModeProvider = DevModeNotifierProvider._();

final class DevModeNotifierProvider
    extends $NotifierProvider<DevModeNotifier, bool> {
  DevModeNotifierProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'devModeProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$devModeNotifierHash();

  @$internal
  @override
  DevModeNotifier create() => DevModeNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$devModeNotifierHash() => r'0ef63005fcd8295910c0ddcafb10f24b5d2a4937';

abstract class _$DevModeNotifier extends $Notifier<bool> {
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
