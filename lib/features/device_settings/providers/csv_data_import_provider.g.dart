// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'csv_data_import_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(CsvDataImportNotifier)
final csvDataImportProvider = CsvDataImportNotifierFamily._();

final class CsvDataImportNotifierProvider
    extends $NotifierProvider<CsvDataImportNotifier, AsyncProgressValue<bool>> {
  CsvDataImportNotifierProvider._(
      {required CsvDataImportNotifierFamily super.from,
      required String super.argument})
      : super(
          retry: null,
          name: r'csvDataImportProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$csvDataImportNotifierHash();

  @override
  String toString() {
    return r'csvDataImportProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  CsvDataImportNotifier create() => CsvDataImportNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncProgressValue<bool> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncProgressValue<bool>>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is CsvDataImportNotifierProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$csvDataImportNotifierHash() =>
    r'823dc539d9891f3728865a4ea452611a3f260b96';

final class CsvDataImportNotifierFamily extends $Family
    with
        $ClassFamilyOverride<CsvDataImportNotifier, AsyncProgressValue<bool>,
            AsyncProgressValue<bool>, AsyncProgressValue<bool>, String> {
  CsvDataImportNotifierFamily._()
      : super(
          retry: null,
          name: r'csvDataImportProvider',
          dependencies: null,
          $allTransitiveDependencies: null,
          isAutoDispose: true,
        );

  CsvDataImportNotifierProvider call(
    String arg,
  ) =>
      CsvDataImportNotifierProvider._(argument: arg, from: this);

  @override
  String toString() => r'csvDataImportProvider';
}

abstract class _$CsvDataImportNotifier
    extends $Notifier<AsyncProgressValue<bool>> {
  late final _$args = ref.$arg as String;
  String get arg => _$args;

  AsyncProgressValue<bool> build(
    String arg,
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
