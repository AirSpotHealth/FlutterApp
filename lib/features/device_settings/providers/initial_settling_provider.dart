import 'package:airspothealth/core/providers/device_provider_lifecycle.dart';
import 'settling_request.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:airspothealth/core/providers/ble_device_communication_provider.dart';
import 'package:airspothealth/features/add_device/providers/ble_device_connection_provider.dart';
import 'package:airspothealth/features/device_graph/providers/ble_device_provider.dart';
import '../models/initial_settling_state.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'initial_settling_provider.g.dart';

@Riverpod(name: 'initialSettlingProvider')
class InitialSettlingNotifier extends _$InitialSettlingNotifier {
  final _request = SettlingRequest();
  void Function()? _stopPolling;
  @override
  AsyncValue<InitialSettlingState> build(String deviceId) {
    ref.onDispose(_request.finish);
    _stopPolling = null;
    final connected = ref.watch(bleDeviceConnectionProvider(deviceId)) ==
        BluetoothBondState.bonded;
    final version =
        ref.watch(bleDeviceProvider(deviceId).select((d) => d.firmwareVersion));
    if (!connected || !InitialSettlingState.supported(version)) {
      return AsyncError(
          'Connect to a Slim running firmware 0.22.4 or later to check settling progress.',
          StackTrace.current);
    }
    _stopPolling = pollWhileObserved(ref, const Duration(seconds: 30), refresh);
    return const AsyncLoading();
  }

  void receive(List<int> frame) {
    _request.finish();
    try {
      final status = InitialSettlingState.fromFrame(frame);
      state = AsyncData(status);
      if (!status.active && status.remainingSeconds == 0) _stopPolling?.call();
    } catch (e, st) {
      state = AsyncError(e, st);
    }
  }

  Future<void> refresh() => _send(InitialSettlingState.request);
  Future<void> _send(List<int> command) => _request.send(
        write: () => ref
            .read(bleDeviceCommunicationProvider(deviceId).notifier)
            .sendCommand(command),
        onStart: () {
          if (command[3] != 0 || state.asData == null) {
            state = const AsyncLoading();
          }
        },
        onError: (error, stack) => state = AsyncError(error, stack),
      );
}
