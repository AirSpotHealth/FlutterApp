// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'native_asc_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(NativeAscNotifier)
final nativeAscProvider = NativeAscNotifierFamily._();

final class NativeAscNotifierProvider
    extends $NotifierProvider<NativeAscNotifier, AsyncValue<NativeAscState>> {
  NativeAscNotifierProvider._(
      {required NativeAscNotifierFamily super.from,
      required String super.argument})
      : super(
          retry: null,
          name: r'nativeAscProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$nativeAscNotifierHash();

  @override
  String toString() {
    return r'nativeAscProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  NativeAscNotifier create() => NativeAscNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<NativeAscState> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<NativeAscState>>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is NativeAscNotifierProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$nativeAscNotifierHash() => r'6189e3bff341b09c08d0dd9b213dce85d8bb1162';

final class NativeAscNotifierFamily extends $Family
    with
        $ClassFamilyOverride<NativeAscNotifier, AsyncValue<NativeAscState>,
            AsyncValue<NativeAscState>, AsyncValue<NativeAscState>, String> {
  NativeAscNotifierFamily._()
      : super(
          retry: null,
          name: r'nativeAscProvider',
          dependencies: null,
          $allTransitiveDependencies: null,
          isAutoDispose: false,
        );

  NativeAscNotifierProvider call(
    String deviceId,
  ) =>
      NativeAscNotifierProvider._(argument: deviceId, from: this);

  @override
  String toString() => r'nativeAscProvider';
}

abstract class _$NativeAscNotifier
    extends $Notifier<AsyncValue<NativeAscState>> {
  late final _$args = ref.$arg as String;
  String get deviceId => _$args;

  AsyncValue<NativeAscState> build(
    String deviceId,
  );
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref
        as $Ref<AsyncValue<NativeAscState>, AsyncValue<NativeAscState>>;
    final element = ref.element as $ClassProviderElement<
        AnyNotifier<AsyncValue<NativeAscState>, AsyncValue<NativeAscState>>,
        AsyncValue<NativeAscState>,
        Object?,
        Object?>;
    return element.handleCreate(
        ref,
        () => build(
              _$args,
            ));
  }
}
