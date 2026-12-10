import 'package:airspothealth/features/device_graph/providers/ble_device_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'ble_device_version_provider.g.dart';

@riverpod
String? bleDeviceVersion(Ref ref, String deviceId) {
  return ref.watch(savedDeviceProvider(deviceId)
      .select((device) => device?.firmwareVersion));
}
