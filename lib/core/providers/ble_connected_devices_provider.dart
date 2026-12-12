import 'package:airspothealth/core/services/ble_service.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'ble_connected_devices_provider.g.dart';

@Riverpod(name: 'bleConnectedDevicesProvider', keepAlive: true)
class BleConnectedDevicesNotifier extends _$BleConnectedDevicesNotifier {
  final BLEService _bleService = BLEService.instance;

  @override
  List<BluetoothDevice> build() => _bleService.connectedDevices();

  void refresh() {
    state = _bleService.connectedDevices();
  }
}
