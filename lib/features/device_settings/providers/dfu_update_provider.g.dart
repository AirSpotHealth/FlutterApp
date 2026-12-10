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
    extends $NotifierProvider<DfuUpdateNotifier, AsyncProgressValue<dynamic>> {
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
  Override overrideWithValue(AsyncProgressValue<dynamic> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncProgressValue<dynamic>>(value),
    );
  }
}

String _$dfuUpdateNotifierHash() => r'5606f2be379c06ab3feda3438c441bf90d262861';

abstract class _$DfuUpdateNotifier
    extends $Notifier<AsyncProgressValue<dynamic>> {
  AsyncProgressValue<dynamic> build();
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
    return element.handleCreate(ref, build);
  }
}
