import 'package:airspothealth/core/providers/device_provider_lifecycle.dart';
import 'settling_request.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:airspothealth/core/providers/ble_device_communication_provider.dart';
import 'package:airspothealth/features/add_device/providers/ble_device_connection_provider.dart';
import 'package:airspothealth/features/device_graph/providers/ble_device_provider.dart';
import '../models/slim_settling_state.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'slim_settling_provider.g.dart';

@Riverpod(name: 'slimSettlingProvider')
class SlimSettlingNotifier extends _$SlimSettlingNotifier {
  final _request = SettlingRequest();
  @override
  AsyncValue<SlimSettlingState> build(String deviceId) {
    ref.onDispose(_request.finish);
    final connected = ref.watch(bleDeviceConnectionProvider(deviceId)) ==
        BluetoothBondState.bonded;
    final version =
        ref.watch(bleDeviceProvider(deviceId).select((d) => d.firmwareVersion));
    if (!connected || !SlimSettlingState.supported(version)) {
      return AsyncError(
          'Connect to a Slim running firmware 0.19.0 or later to check settling progress.',
          StackTrace.current);
    }
    pollWhileObserved(ref, const Duration(seconds: 15), refresh);
    return const AsyncLoading();
  }

  void receive(List<int> frame) {
    _request.finish();
    try {
      state = AsyncData(SlimSettlingState.fromFrame(frame));
    } catch (e, st) {
      state = AsyncError(e, st);
    }
  }

  Future<void> refresh() => _send(SlimSettlingState.request());
  Future<void> act(int action) async {
    final current = state.asData?.value;
    if (current == null) return;
    await _send(SlimSettlingState.request(
        action: action, generation: current.generation));
  }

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
