import 'dart:async';

import 'package:airspothealth/core/models/device_data.dart';
import 'package:airspothealth/core/providers/auto_sync_preference_provider.dart';
import 'package:airspothealth/core/providers/auto_sync_provider.dart';
import 'package:airspothealth/core/services/cloud_sync_access.dart';
import 'package:airspothealth/core/services/prefs_service.dart';
import 'package:airspothealth/core/services/supabase_service.dart';
import 'package:airspothealth/core/services/sync_service.dart';
import 'package:airspothealth/core/utils/storage_keys.dart';
import 'package:airspothealth/core/widgets/sync_status_indicator.dart';
import 'package:airspothealth/features/app_setup/providers/dev_mode_provider.dart';
import 'package:airspothealth/features/device_settings/widgets/cloud_sync_setting_widget.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class _Account extends Fake implements SupabaseService {
  String? userId = 'first';
  final claim = Completer<void>();
  int claims = 0;

  @override
  User? get currentUser => userId == null
      ? null
      : User(
          id: userId!,
          appMetadata: {},
          userMetadata: {},
          aud: 'authenticated',
          createdAt: '');

  @override
  Future<void> claimDevice(String deviceId,
      {String? deviceName, String? deviceAlias}) {
    claims++;
    return claim.future;
  }
}

class _Uploads extends Fake implements SyncService {
  int uploads = 0;

  @override
  Future<void> syncData(
      {required String targetDeviceId, required String sourceDeviceId}) async {
    uploads++;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({'auto_sync_enabled': true});
    await PrefsService().initialize();
  });

  test('account change during a claim stops a multi-day sync before upload',
      () async {
    await PrefsService().setBool(StorageKeys.devMode, true);
    final account = _Account();
    final uploads = _Uploads();
    final container = ProviderContainer(overrides: [
      autoSyncProvider.overrideWith(
          () => AutoSyncNotifier(account: account, sync: uploads)),
    ]);
    addTearDown(container.dispose);
    final job = container
        .read(autoSyncProvider.notifier)
        .syncNow(serialNumber: '12345', bleDeviceId: 'screen');
    expect(account.claims, 1);
    account.userId = 'second';
    account.claim.complete();
    await job;
    expect(uploads.uploads, 0);
    expect(container.read(deviceSyncStateProvider('12345')).status,
        SyncStatus.idle);
  });

  testWidgets('background timers drop work after account change or disposal',
      (tester) async {
    await PrefsService().setBool(StorageKeys.devMode, true);
    final account = _Account();
    final container = ProviderContainer(overrides: [
      autoSyncProvider.overrideWith(
          () => AutoSyncNotifier(account: account, sync: _Uploads())),
      autoSyncPreferenceProvider.overrideWithBuild((ref, notifier) => true),
    ]);
    final sync = container.read(autoSyncProvider.notifier);
    sync.triggerSync(serialNumber: '12345', bleDeviceId: 'screen');
    account.userId = 'second';
    await tester.pump(const Duration(seconds: 31));
    expect(account.claims, 0);
    sync.triggerSync(serialNumber: '12345', bleDeviceId: 'screen');
    container.dispose();
    await tester.pump(const Duration(seconds: 31));
    expect(account.claims, 0);
  });

  test('saved auto-sync on cannot enable cloud access outside dev mode',
      () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    expect(CloudSyncAccess.enabled, false);
    expect(CloudSyncAccess.requireEnabled, throwsStateError);
    expect(container.read(autoSyncPreferenceProvider), false);
    await container.read(autoSyncPreferenceProvider.notifier).setEnabled(true);
    expect(container.read(autoSyncPreferenceProvider), false);
  });

  test('dev mode enables access and disabling it revokes access immediately',
      () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final mode = container.read(devModeProvider.notifier);
    mode.enableDevMode();
    expect(CloudSyncAccess.enabled, true);
    expect(container.read(autoSyncPreferenceProvider), true);
    await container.read(autoSyncPreferenceProvider.notifier).setEnabled(false);
    mode.disableDevMode();
    expect(CloudSyncAccess.enabled, false);
    expect(container.read(autoSyncPreferenceProvider), false);
    mode.enableDevMode();
    container.read(autoSyncPreferenceProvider);
    await Future<void>.delayed(Duration.zero);
    expect(container.read(autoSyncPreferenceProvider), false);
  });

  test('service entry points block sync and claims outside dev mode', () async {
    await Supabase.initialize(
      url: 'https://example.supabase.co',
      publishableKey: 'test-only',
      authOptions: const FlutterAuthClientOptions(autoRefreshToken: false),
    );
    addTearDown(() => Supabase.instance.dispose());
    final reading =
        DeviceData(deviceId: 'test', dateTime: DateTime(2026), value: 600);
    await expectLater(SupabaseService().claimDevice('test'), throwsStateError);
    await expectLater(
        SupabaseService().uploadReadings([reading]), throwsStateError);
    await expectLater(
        SyncService().syncData(targetDeviceId: 'test', sourceDeviceId: 'test'),
        throwsStateError);
    // Immediate background uploads silently stop and leave local data unsynced.
    await SyncService().uploadImmediateReading(reading, targetDeviceId: 'test');
    expect(reading.synced, false);
  });

  testWidgets('cloud controls and status stay hidden outside dev mode',
      (tester) async {
    await tester.pumpWidget(const ProviderScope(
        child: MaterialApp(
            home: Scaffold(
      body: Column(children: [
        CloudSyncSettingWidget(deviceId: 'test'),
        SyncStatusIndicator(deviceId: 'test'),
      ]),
    ))));
    expect(find.text('Cloud Sync'), findsNothing);
    expect(find.byIcon(Icons.cloud_outlined), findsNothing);
  });
}
