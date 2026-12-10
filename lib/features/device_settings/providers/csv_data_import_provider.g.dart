// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'csv_data_import_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(CsvDataImportNotifier)
final csvDataImportProvider = CsvDataImportNotifierFamily._();

final class CsvDataImportNotifierProvider extends $NotifierProvider<
    CsvDataImportNotifier, AsyncProgressValue<dynamic>> {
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
  Override overrideWithValue(AsyncProgressValue<dynamic> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncProgressValue<dynamic>>(value),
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
    r'1ba3b7ee400944d7d50be574dbf4acdc334dd80c';

final class CsvDataImportNotifierFamily extends $Family
    with
        $ClassFamilyOverride<CsvDataImportNotifier, AsyncProgressValue<dynamic>,
            AsyncProgressValue<dynamic>, AsyncProgressValue<dynamic>, String> {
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
