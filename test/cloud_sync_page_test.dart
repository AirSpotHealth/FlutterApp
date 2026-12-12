import 'dart:async';

import 'package:airspothealth/core/models/ble_device.dart';
import 'package:airspothealth/core/providers/auto_sync_preference_provider.dart';
import 'package:airspothealth/core/providers/auto_sync_provider.dart';
import 'package:airspothealth/core/providers/ble_saved_devices_provider.dart';
import 'package:airspothealth/core/services/supabase_service.dart';
import 'package:airspothealth/features/app_setup/providers/dev_mode_provider.dart';
import 'package:airspothealth/features/auth/providers/cloud_account_provider.dart';
import 'package:airspothealth/features/device_settings/models/device_sensor_config_data.dart';
import 'package:airspothealth/features/device_settings/models/progress_model.dart';
import 'package:airspothealth/features/device_settings/pages/cloud_sync_page.dart';
import 'package:airspothealth/features/device_settings/providers/sensor_configuration_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class _Account extends Fake implements SupabaseService {
  final events = StreamController<AuthState>.broadcast();
  final signIn = Completer<void>();
  int attempts = 0;
  @override
  User? currentUser;
  @override
  Stream<AuthState> get authStateChanges => events.stream;
  @override
  Future<void> signInWithGoogle() {
    attempts++;
    return signIn.future;
  }

  void change(User? user) {
    currentUser = user;
    events.add(user == null
        ? const AuthState(AuthChangeEvent.signedOut, null)
        : AuthState(AuthChangeEvent.signedIn,
            Session(accessToken: 'test', tokenType: 'bearer', user: user)));
  }
}

void main() {
  testWidgets(
      'cloud sync reacts to sign-in, serial readiness and sign-out on the same route',
      (tester) async {
    const id = 'screen';
    final account = _Account();
    addTearDown(account.events.close);
    var configReads = 0;
    final container = ProviderContainer(overrides: [
      devModeProvider.overrideWithBuild((ref, _) => true),
      cloudAccountProvider.overrideWith(() => CloudAccount(service: account)),
      autoSyncPreferenceProvider.overrideWithBuild((ref, _) => true),
      bleSavedDevicesProvider.overrideWithBuild((ref, _) => [
            BleDevice(
                deviceId: id,
                name: 'Screen',
                address: 'test',
                platform: 'ios',
                alias: 'Lab sensor')
          ]),
      sensorConfigurationProvider(id).overrideWithBuild((ref, _) {
        configReads++;
        return const AsyncNone();
      }),
      deviceSyncStateProvider('serial')
          .overrideWithValue(const DeviceSyncState()),
    ]);
    addTearDown(container.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: CloudSyncPage(deviceId: id))));
    expect(configReads, 0);
    await tester.tap(find.text('Sign in with Google'));
    await tester.pump();
    await tester.tap(find.text('Sign in with Google'));
    expect(account.attempts, 1);
    account.signIn.complete();
    account.change(const User(
        id: 'tester',
        email: 'tester@example.com',
        appMetadata: {},
        userMetadata: {},
        aud: 'authenticated',
        createdAt: ''));
    await tester.pumpAndSettle();
    expect(find.text('tester@example.com'), findsOneWidget);
    expect(find.text('Lab sensor'), findsOneWidget);
    expect(configReads, 1);
    ElevatedButton syncButton() => tester.widget<ElevatedButton>(
        find.widgetWithText(ElevatedButton, 'Sync Now'));
    expect(syncButton().onPressed, isNull);
    container
        .read(sensorConfigurationProvider(id).notifier)
        .updateSensorConfigData(const DeviceSensorConfigData(
            temperatureOffset: 0,
            sensorAltitude: 0,
            ambientPressure: 0,
            ascEnabled: false,
            ascTarget: 400,
            serialNumber: 'serial',
            sensorVariant: 'Screen'));
    await tester.pumpAndSettle();
    expect(syncButton().onPressed, isNotNull);
    account.change(null);
    await tester.pumpAndSettle();
    expect(find.text('Sign in with Google'), findsOneWidget);
    expect(find.text('tester@example.com'), findsNothing);
  });
}
