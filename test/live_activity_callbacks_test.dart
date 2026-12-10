import 'dart:async';

import 'package:airspothealth/core/models/live_activity_model.dart';
import 'package:airspothealth/core/services/live_activity_service.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final service = LiveActivityService();

  Future<void> nativeCall(String method, [Object? arguments]) async {
    const codec = StandardMethodCodec();
    final reply = Completer<ByteData?>();
    await TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .handlePlatformMessage(
            LiveActivityService.platform.name,
            codec.encodeMethodCall(MethodCall(method, arguments)),
            reply.complete);
    codec.decodeEnvelope((await reply.future)!);
  }

  test(
      'native refresh targets the current registration, including after reconnect',
      () async {
    final calls = <String>[];
    final unregisterOld = service.registerDeviceCallbacks('screen',
        onRefresh: () => calls.add('old'), onDismiss: () {});
    final unregister = service.registerDeviceCallbacks('screen',
        onRefresh: () => calls.add('screen'),
        onDismiss: () => calls.add('dismiss screen'));
    final unregisterSlim = service.registerDeviceCallbacks('slim',
        onRefresh: () => calls.add('slim'),
        onDismiss: () => calls.add('dismiss slim'));
    addTearDown(unregister);
    addTearDown(unregisterSlim);
    unregisterOld();
    await nativeCall('onRefreshRequested', {'deviceId': 'screen'});
    await nativeCall('onRefreshRequested', {'deviceId': 'missing'});
    await nativeCall('onRefreshRequested', {'deviceId': 1});
    await nativeCall('onRefreshRequested', {});
    await nativeCall('onLiveActivityDismissed', {'deviceId': 'slim'});
    expect(calls, ['screen', 'screen', 'slim', 'dismiss slim']);
    service.clearAllDeviceCallbacks('screen');
    calls.clear();
    await nativeCall('onRefreshRequested');
    expect(calls, ['slim']);
  });

  test(
      'broadcast dismissal reaches active devices and keeps their last reading',
      () async {
    final calls = <String>[];
    final active = service.registerDeviceCallbacks('screen',
        onDismiss: () => calls.add('screen'));
    final inactive = service.registerDeviceCallbacks('slim',
        onDismiss: () => calls.add('slim'));
    addTearDown(active);
    addTearDown(inactive);
    addTearDown(() => service.clearDeviceData('screen'));
    final reading = LiveActivityModel(
        deviceId: 'screen',
        deviceName: 'Office',
        co2Value: 650,
        powerMode: 'Low',
        batteryLevel: 80,
        isCharging: false,
        alarmEnabled: false,
        vibrationEnabled: false,
        isConnected: true,
        co2History: [650],
        greenUpperLimit: 800,
        yellowUpperLimit: 1200,
        graphMaxValue: 800,
        graphMinValue: 500,
        isRefreshing: false,
        greenZonePercentage: 100,
        yellowZonePercentage: 0,
        redZonePercentage: 0,
        dominantZone: 'Green',
        dominantZonePercentage: 100);
    for (final target in [
      null,
      {'deviceId': 'all'}
    ]) {
      await service.updateLiveActivity(data: reading, deviceId: 'screen');
      await nativeCall('onLiveActivityDismissed', target);
      expect(service.getActiveDevices(), isEmpty);
      expect(service.getLastDeviceData('screen')?.co2Value, 650);
    }
    expect(calls, ['screen', 'screen']);
  });
}
