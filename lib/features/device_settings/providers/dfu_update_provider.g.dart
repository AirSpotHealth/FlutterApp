// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'dfu_update_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(DfuUpdateNotifier)
final dfuUpdateProvider = DfuUpdateNotifierProvider._();

final class DfuUpdateNotifierProvider
    extends $NotifierProvider<DfuUpdateNotifier, AsyncProgressValue<String?>> {
  DfuUpdateNotifierProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'dfuUpdateProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$dfuUpdateNotifierHash();

  @$internal
  @override
  DfuUpdateNotifier create() => DfuUpdateNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncProgressValue<String?> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncProgressValue<String?>>(value),
    );
  }
}

String _$dfuUpdateNotifierHash() => r'b20d539e48f6507dda096bb3133a06e773b9d3ce';

abstract class _$DfuUpdateNotifier
    extends $Notifier<AsyncProgressValue<String?>> {
  AsyncProgressValue<String?> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref
        as $Ref<AsyncProgressValue<String?>, AsyncProgressValue<String?>>;
    final element = ref.element as $ClassProviderElement<
        AnyNotifier<AsyncProgressValue<String?>, AsyncProgressValue<String?>>,
        AsyncProgressValue<String?>,
        Object?,
        Object?>;
    return element.handleCreate(ref, build);
  }
}
