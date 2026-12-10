import 'package:airspothealth/core/providers/bluetooth_state_provider.dart';
import 'package:airspothealth/core/providers/gps_state_provider.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:geolocator/geolocator.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'services_status_provider.g.dart';

@Riverpod(name: 'servicesStatusProvider', keepAlive: true)
class ServicesStatusNotifier extends _$ServicesStatusNotifier {
  @override
  Map<Service, bool> build() {
    final bluetoothEnabled =
        ref.watch(bluetoothStateProvider) == BluetoothAdapterState.on;

    final locationEnabled =
        ref.watch(gpsStateProvider) == ServiceStatus.enabled;

    return {
      Service.bluetoothService: bluetoothEnabled,
      Service.locationService: locationEnabled,
    };
  }
}

enum Service {
  bluetoothService,
  locationService,
}
