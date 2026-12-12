// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ble_search_results_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(BleScanResultsNotifier)
final bluetoothSearchResultsProvider = BleScanResultsNotifierProvider._();

final class BleScanResultsNotifierProvider extends $NotifierProvider<
    BleScanResultsNotifier,
    (
      bool,
      List<BluetoothDevice>,
    )> {
  BleScanResultsNotifierProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'bluetoothSearchResultsProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$bleScanResultsNotifierHash();

  @$internal
  @override
  BleScanResultsNotifier create() => BleScanResultsNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(
      (
        bool,
        List<BluetoothDevice>,
      ) value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<
          (
            bool,
            List<BluetoothDevice>,
          )>(value),
    );
  }
}

String _$bleScanResultsNotifierHash() =>
    r'9a4b4c4df6b1344abacc44c6a503d6fc35b640c8';

abstract class _$BleScanResultsNotifier extends $Notifier<
    (
      bool,
      List<BluetoothDevice>,
    )> {
  (
    bool,
    List<BluetoothDevice>,
  ) build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<
        (
          bool,
          List<BluetoothDevice>,
        ),
        (
          bool,
          List<BluetoothDevice>,
        )>;
    final element = ref.element as $ClassProviderElement<
        AnyNotifier<
            (
              bool,
              List<BluetoothDevice>,
            ),
            (
              bool,
              List<BluetoothDevice>,
            )>,
        (
          bool,
          List<BluetoothDevice>,
        ),
        Object?,
        Object?>;
    return element.handleCreate(ref, build);
  }
}
