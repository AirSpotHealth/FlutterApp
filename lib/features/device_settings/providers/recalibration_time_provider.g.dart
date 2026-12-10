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
    RecalibrationTimeNotifier, AsyncProgressValue<int>> {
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
  Override overrideWithValue(AsyncProgressValue<int> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncProgressValue<int>>(value),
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
    r'2653c69b33893f48134e035d2c68b73ae33e646a';

final class RecalibrationTimeNotifierFamily extends $Family
    with
        $ClassFamilyOverride<RecalibrationTimeNotifier, AsyncProgressValue<int>,
            AsyncProgressValue<int>, AsyncProgressValue<int>, String> {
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
    extends $Notifier<AsyncProgressValue<int>> {
  late final _$args = ref.$arg as String;
  String get arg => _$args;

  AsyncProgressValue<int> build(
    String arg,
  );
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref as $Ref<AsyncProgressValue<int>, AsyncProgressValue<int>>;
    final element = ref.element as $ClassProviderElement<
        AnyNotifier<AsyncProgressValue<int>, AsyncProgressValue<int>>,
        AsyncProgressValue<int>,
        Object?,
        Object?>;
    return element.handleCreate(
        ref,
        () => build(
              _$args,
            ));
  }
}
