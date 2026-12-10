// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'recalibration_time_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(RecalibrationTimeNotifier)
final recalibrationTimeProvider = RecalibrationTimeNotifierFamily._();

final class RecalibrationTimeNotifierProvider extends $NotifierProvider<
    RecalibrationTimeNotifier, AsyncProgressValue<dynamic>> {
  RecalibrationTimeNotifierProvider._(
      {required RecalibrationTimeNotifierFamily super.from,
      required String super.argument})
      : super(
          retry: null,
          name: r'recalibrationTimeProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$recalibrationTimeNotifierHash();

  @override
  String toString() {
    return r'recalibrationTimeProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  RecalibrationTimeNotifier create() => RecalibrationTimeNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncProgressValue<dynamic> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncProgressValue<dynamic>>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is RecalibrationTimeNotifierProvider &&
        other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$recalibrationTimeNotifierHash() =>
    r'bf1c678635ec17d4f3793809777c864248573583';

final class RecalibrationTimeNotifierFamily extends $Family
    with
        $ClassFamilyOverride<
            RecalibrationTimeNotifier,
            AsyncProgressValue<dynamic>,
            AsyncProgressValue<dynamic>,
            AsyncProgressValue<dynamic>,
            String> {
  RecalibrationTimeNotifierFamily._()
      : super(
          retry: null,
          name: r'recalibrationTimeProvider',
          dependencies: null,
          $allTransitiveDependencies: null,
          isAutoDispose: true,
        );

  RecalibrationTimeNotifierProvider call(
    String arg,
  ) =>
      RecalibrationTimeNotifierProvider._(argument: arg, from: this);

  @override
  String toString() => r'recalibrationTimeProvider';
}

abstract class _$RecalibrationTimeNotifier
    extends $Notifier<AsyncProgressValue<dynamic>> {
  late final _$args = ref.$arg as String;
  String get arg => _$args;

  AsyncProgressValue<dynamic> build(
    String arg,
  );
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
    return element.handleCreate(
        ref,
        () => build(
              _$args,
            ));
  }
}
