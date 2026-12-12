import 'package:airspothealth/core/services/ble_service.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'ble_search_results_provider.g.dart';

@Riverpod(name: 'bluetoothSearchResultsProvider')
class BleScanResultsNotifier extends _$BleScanResultsNotifier {
  final BLEService _bleService = BLEService.instance;

  List<BluetoothDevice> get devices => state.$2;

  bool get isScanning => state.$1;

  @override
  (bool, List<BluetoothDevice>) build() {
    final resultsSubscription = _bleService.scanResults().listen((event) {
      state = (isScanning, event);
    });

    final scanningSubscription = _bleService.isScanning.listen((event) {
      state = (event, devices);
    });

    ref.onDispose(() {
      resultsSubscription.cancel();
      scanningSubscription.cancel();
    });

    return (_bleService.isScanningNow, <BluetoothDevice>[]);
  }

  void startScan() {
    if (isScanning) {
      return;
    }

    if (_bleService.isScanningNow) {
      return;
    }

    _bleService.startScan();
  }

  void stopScan() {
    _bleService.stopScan();
  }
}
