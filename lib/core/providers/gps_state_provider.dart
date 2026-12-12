import 'package:material_ui/material_ui.dart';
import 'package:geolocator/geolocator.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'gps_state_provider.g.dart';

@Riverpod(name: 'gpsStateProvider', keepAlive: true)
class GpsStateNotifier extends _$GpsStateNotifier {
  @override
  ServiceStatus build() {
    Geolocator.getServiceStatusStream().listen((status) {
      state = status;
    });

    Geolocator.isLocationServiceEnabled().then((enabled) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        state = enabled ? ServiceStatus.enabled : ServiceStatus.disabled;
      });
    });

    return ServiceStatus.enabled;
  }
}
