// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'test_results_export_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(TestResultsExportNotifier)
final testResultsExportProvider = TestResultsExportNotifierFamily._();

final class TestResultsExportNotifierProvider extends $NotifierProvider<
    TestResultsExportNotifier, AsyncProgressValue<bool>> {
  TestResultsExportNotifierProvider._(
      {required TestResultsExportNotifierFamily super.from,
      required String super.argument})
      : super(
          retry: null,
          name: r'testResultsExportProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$testResultsExportNotifierHash();

  @override
  String toString() {
    return r'testResultsExportProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  TestResultsExportNotifier create() => TestResultsExportNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncProgressValue<bool> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncProgressValue<bool>>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is TestResultsExportNotifierProvider &&
        other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$testResultsExportNotifierHash() =>
    r'adad1b58f56577e4536ff2cdf8f2df7ee093646c';

final class TestResultsExportNotifierFamily extends $Family
    with
        $ClassFamilyOverride<
            TestResultsExportNotifier,
            AsyncProgressValue<bool>,
            AsyncProgressValue<bool>,
            AsyncProgressValue<bool>,
            String> {
  TestResultsExportNotifierFamily._()
      : super(
          retry: null,
          name: r'testResultsExportProvider',
          dependencies: null,
          $allTransitiveDependencies: null,
          isAutoDispose: true,
        );

  TestResultsExportNotifierProvider call(
    String deviceId,
  ) =>
      TestResultsExportNotifierProvider._(argument: deviceId, from: this);

  @override
  String toString() => r'testResultsExportProvider';
}

abstract class _$TestResultsExportNotifier
    extends $Notifier<AsyncProgressValue<bool>> {
  late final _$args = ref.$arg as String;
  String get deviceId => _$args;

  AsyncProgressValue<bool> build(
    String deviceId,
  );
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref as $Ref<AsyncProgressValue<bool>, AsyncProgressValue<bool>>;
    final element = ref.element as $ClassProviderElement<
        AnyNotifier<AsyncProgressValue<bool>, AsyncProgressValue<bool>>,
        AsyncProgressValue<bool>,
        Object?,
        Object?>;
    return element.handleCreate(
        ref,
        () => build(
              _$args,
            ));
  }
}
