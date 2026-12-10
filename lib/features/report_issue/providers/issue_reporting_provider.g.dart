// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'issue_reporting_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Provider for issue reporting state

@ProviderFor(IssueReportingNotifier)
final issueReportingProvider = IssueReportingNotifierProvider._();

/// Provider for issue reporting state
final class IssueReportingNotifierProvider
    extends $NotifierProvider<IssueReportingNotifier, IssueReportingState> {
  /// Provider for issue reporting state
  IssueReportingNotifierProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'issueReportingProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$issueReportingNotifierHash();

  @$internal
  @override
  IssueReportingNotifier create() => IssueReportingNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(IssueReportingState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<IssueReportingState>(value),
    );
  }
}

String _$issueReportingNotifierHash() =>
    r'c83e36cdfebe157ae223d8d42fee0615d0374479';

/// Provider for issue reporting state

abstract class _$IssueReportingNotifier extends $Notifier<IssueReportingState> {
  IssueReportingState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<IssueReportingState, IssueReportingState>;
    final element = ref.element as $ClassProviderElement<
        AnyNotifier<IssueReportingState, IssueReportingState>,
        IssueReportingState,
        Object?,
        Object?>;
    return element.handleCreate(ref, build);
  }
}
