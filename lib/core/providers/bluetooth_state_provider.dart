import 'package:airspothealth/core/services/device_repository.dart';
import 'package:airspothealth/core/providers/ble_saved_devices_provider.dart';
import 'package:airspothealth/core/services/ble_service.dart';
import 'package:airspothealth/features/add_device/providers/ble_device_connection_provider.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'bluetooth_state_provider.g.dart';

@Riverpod(name: 'bluetoothStateProvider', keepAlive: true)
class BluetoothStateNotifier extends _$BluetoothStateNotifier {
  final BLEService _bleService = BLEService.instance;

  @override
  BluetoothAdapterState build() {
    var transition = 0;
    ref.onDispose(() => transition++);
    final subscription = _bleService.adapterState.listen((newState) {
      if (newState == state) return;
      final current = ++transition;
      if (newState == BluetoothAdapterState.on) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (current == transition) _connectToDevices();
        });
      }

      state = newState;
    });

    ref.onDispose(subscription.cancel);
    return _bleService.adapterStateNow;
  }

  void _connectToDevices() {
    for (final device in ref.read(bleSavedDevicesProvider)) {
      final settings =
          ref.read(deviceRepositoryProvider(device.deviceId)).settings();
      if (settings.autoConnect) {
        ref
            .read(bleDeviceConnectionProvider(device.deviceId).notifier)
            .connectBackground();
      }
    }
  }
}
