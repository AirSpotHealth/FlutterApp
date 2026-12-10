import 'package:airspothealth/core/models/ble_device.dart';
import 'package:airspothealth/core/providers/ble_saved_devices_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'ble_device_provider.g.dart';

@riverpod
BleDevice? savedDevice(Ref ref, String deviceId) =>
    ref.watch(bleSavedDevicesProvider.select((devices) =>
        devices.where((device) => device.deviceId == deviceId).firstOrNull));

@Riverpod(keepAlive: true)
BleDevice bleDevice(Ref ref, String deviceId) =>
    ref.watch(savedDeviceProvider(deviceId)) ??
    (throw StateError('Device $deviceId is no longer saved'));
