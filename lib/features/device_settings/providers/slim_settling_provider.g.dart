// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'slim_settling_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(SlimSettlingNotifier)
final slimSettlingProvider = SlimSettlingNotifierFamily._();

final class SlimSettlingNotifierProvider extends $NotifierProvider<
    SlimSettlingNotifier, AsyncValue<SlimSettlingState>> {
  SlimSettlingNotifierProvider._(
      {required SlimSettlingNotifierFamily super.from,
      required String super.argument})
      : super(
          retry: null,
          name: r'slimSettlingProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$slimSettlingNotifierHash();

  @override
  String toString() {
    return r'slimSettlingProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  SlimSettlingNotifier create() => SlimSettlingNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<SlimSettlingState> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride:
          $SyncValueProvider<AsyncValue<SlimSettlingState>>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is SlimSettlingNotifierProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$slimSettlingNotifierHash() =>
    r'025b2ac86bd134889e324fc7501e1697b7f2d71f';

final class SlimSettlingNotifierFamily extends $Family
    with
        $ClassFamilyOverride<
            SlimSettlingNotifier,
            AsyncValue<SlimSettlingState>,
            AsyncValue<SlimSettlingState>,
            AsyncValue<SlimSettlingState>,
            String> {
  SlimSettlingNotifierFamily._()
      : super(
          retry: null,
          name: r'slimSettlingProvider',
          dependencies: null,
          $allTransitiveDependencies: null,
          isAutoDispose: false,
        );

  SlimSettlingNotifierProvider call(
    String deviceId,
  ) =>
      SlimSettlingNotifierProvider._(argument: deviceId, from: this);

  @override
  String toString() => r'slimSettlingProvider';
}

abstract class _$SlimSettlingNotifier
    extends $Notifier<AsyncValue<SlimSettlingState>> {
  late final _$args = ref.$arg as String;
  String get deviceId => _$args;

  AsyncValue<SlimSettlingState> build(
    String deviceId,
  );
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref
        as $Ref<AsyncValue<SlimSettlingState>, AsyncValue<SlimSettlingState>>;
    final element = ref.element as $ClassProviderElement<
        AnyNotifier<AsyncValue<SlimSettlingState>,
            AsyncValue<SlimSettlingState>>,
        AsyncValue<SlimSettlingState>,
        Object?,
        Object?>;
    return element.handleCreate(
        ref,
        () => build(
              _$args,
            ));
  }
}
