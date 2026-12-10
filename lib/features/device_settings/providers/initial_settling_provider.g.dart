// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'initial_settling_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(InitialSettlingNotifier)
final initialSettlingProvider = InitialSettlingNotifierFamily._();

final class InitialSettlingNotifierProvider extends $NotifierProvider<
    InitialSettlingNotifier, AsyncValue<InitialSettlingState>> {
  InitialSettlingNotifierProvider._(
      {required InitialSettlingNotifierFamily super.from,
      required String super.argument})
      : super(
          retry: null,
          name: r'initialSettlingProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$initialSettlingNotifierHash();

  @override
  String toString() {
    return r'initialSettlingProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  InitialSettlingNotifier create() => InitialSettlingNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<InitialSettlingState> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride:
          $SyncValueProvider<AsyncValue<InitialSettlingState>>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is InitialSettlingNotifierProvider &&
        other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$initialSettlingNotifierHash() =>
    r'76124a5cc75d9f7e3ec97d018df0c17704219f74';

final class InitialSettlingNotifierFamily extends $Family
    with
        $ClassFamilyOverride<
            InitialSettlingNotifier,
            AsyncValue<InitialSettlingState>,
            AsyncValue<InitialSettlingState>,
            AsyncValue<InitialSettlingState>,
            String> {
  InitialSettlingNotifierFamily._()
      : super(
          retry: null,
          name: r'initialSettlingProvider',
          dependencies: null,
          $allTransitiveDependencies: null,
          isAutoDispose: true,
        );

  InitialSettlingNotifierProvider call(
    String deviceId,
  ) =>
      InitialSettlingNotifierProvider._(argument: deviceId, from: this);

  @override
  String toString() => r'initialSettlingProvider';
}

abstract class _$InitialSettlingNotifier
    extends $Notifier<AsyncValue<InitialSettlingState>> {
  late final _$args = ref.$arg as String;
  String get deviceId => _$args;

  AsyncValue<InitialSettlingState> build(
    String deviceId,
  );
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<InitialSettlingState>,
        AsyncValue<InitialSettlingState>>;
    final element = ref.element as $ClassProviderElement<
        AnyNotifier<AsyncValue<InitialSettlingState>,
            AsyncValue<InitialSettlingState>>,
        AsyncValue<InitialSettlingState>,
        Object?,
        Object?>;
    return element.handleCreate(
        ref,
        () => build(
              _$args,
            ));
  }
}
