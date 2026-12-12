// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'submission_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(SubmissionNotifier)
final submissionProvider = SubmissionNotifierFamily._();

final class SubmissionNotifierProvider
    extends $NotifierProvider<SubmissionNotifier, SubmissionState> {
  SubmissionNotifierProvider._(
      {required SubmissionNotifierFamily super.from,
      required String super.argument})
      : super(
          retry: null,
          name: r'submissionProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$submissionNotifierHash();

  @override
  String toString() {
    return r'submissionProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  SubmissionNotifier create() => SubmissionNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SubmissionState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SubmissionState>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is SubmissionNotifierProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$submissionNotifierHash() =>
    r'cf93160c220a92967cf50a3bd0a9ae2ab408dd2a';

final class SubmissionNotifierFamily extends $Family
    with
        $ClassFamilyOverride<SubmissionNotifier, SubmissionState,
            SubmissionState, SubmissionState, String> {
  SubmissionNotifierFamily._()
      : super(
          retry: null,
          name: r'submissionProvider',
          dependencies: null,
          $allTransitiveDependencies: null,
          isAutoDispose: false,
        );

  SubmissionNotifierProvider call(
    String deviceId,
  ) =>
      SubmissionNotifierProvider._(argument: deviceId, from: this);

  @override
  String toString() => r'submissionProvider';
}

abstract class _$SubmissionNotifier extends $Notifier<SubmissionState> {
  late final _$args = ref.$arg as String;
  String get deviceId => _$args;

  SubmissionState build(
    String deviceId,
  );
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<SubmissionState, SubmissionState>;
    final element = ref.element as $ClassProviderElement<
        AnyNotifier<SubmissionState, SubmissionState>,
        SubmissionState,
        Object?,
        Object?>;
    return element.handleCreate(
        ref,
        () => build(
              _$args,
            ));
  }
}
