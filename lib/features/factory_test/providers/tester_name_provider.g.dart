// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'tester_name_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(TesterNameNotifier)
final testerNameProvider = TesterNameNotifierProvider._();

final class TesterNameNotifierProvider
    extends $NotifierProvider<TesterNameNotifier, String> {
  TesterNameNotifierProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'testerNameProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$testerNameNotifierHash();

  @$internal
  @override
  TesterNameNotifier create() => TesterNameNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(String value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<String>(value),
    );
  }
}

String _$testerNameNotifierHash() =>
    r'fae26f9f3bdc4a879e19b6c8a42b794b1d3b00f0';

abstract class _$TesterNameNotifier extends $Notifier<String> {
  String build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<String, String>;
    final element = ref.element as $ClassProviderElement<
        AnyNotifier<String, String>, String, Object?, Object?>;
    return element.handleCreate(ref, build);
  }
}
