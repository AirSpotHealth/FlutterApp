// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'populate_fake_data_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(PopulateFakeDataNotifier)
final populateFakeDataProvider = PopulateFakeDataNotifierFamily._();

final class PopulateFakeDataNotifierProvider extends $NotifierProvider<
    PopulateFakeDataNotifier, AsyncProgressValue<dynamic>> {
  PopulateFakeDataNotifierProvider._(
      {required PopulateFakeDataNotifierFamily super.from,
      required String super.argument})
      : super(
          retry: null,
          name: r'populateFakeDataProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$populateFakeDataNotifierHash();

  @override
  String toString() {
    return r'populateFakeDataProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  PopulateFakeDataNotifier create() => PopulateFakeDataNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncProgressValue<dynamic> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncProgressValue<dynamic>>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is PopulateFakeDataNotifierProvider &&
        other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$populateFakeDataNotifierHash() =>
    r'0b37c9df2bf0277d584129a976a28048bc819444';

final class PopulateFakeDataNotifierFamily extends $Family
    with
        $ClassFamilyOverride<
            PopulateFakeDataNotifier,
            AsyncProgressValue<dynamic>,
            AsyncProgressValue<dynamic>,
            AsyncProgressValue<dynamic>,
            String> {
  PopulateFakeDataNotifierFamily._()
      : super(
          retry: null,
          name: r'populateFakeDataProvider',
          dependencies: null,
          $allTransitiveDependencies: null,
          isAutoDispose: false,
        );

  PopulateFakeDataNotifierProvider call(
    String arg,
  ) =>
      PopulateFakeDataNotifierProvider._(argument: arg, from: this);

  @override
  String toString() => r'populateFakeDataProvider';
}

abstract class _$PopulateFakeDataNotifier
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
