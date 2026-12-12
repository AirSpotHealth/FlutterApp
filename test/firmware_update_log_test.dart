import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:airspothealth/features/device_settings/service/firmware_update_log.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));
  test('update log survives a new recorder and is scoped to the device',
      () async {
    final log = FirmwareUpdateLog();
    final first = log.start('rob', {'target_version': '0.22.9'});
    log.record(first, 'image_state', {'confirmed': false});
    log.record(first, 'failed', {'detail': 'disconnected'});
    final second = log.start('another device', {});
    log.record(second, 'success');
    final saved = await log.export('rob');
    expect(await FirmwareUpdateLog().export('rob'), contains('disconnected'));
    final sessions = jsonDecode(saved)['sessions'] as List;
    expect(sessions, hasLength(1));
    expect(sessions.single['events'].last['event'], 'failed');
    expect(saved, isNot(contains('another device')));
  });
  test(
      'retention bounds sessions and events while preserving the final outcome',
      () async {
    final log = FirmwareUpdateLog();
    for (var i = 0; i < 10; i++) {
      final id = log.start('rob', {'attempt': i});
      for (var e = 0; e < 305; e++) {
        log.record(id, 'check');
      }
      log.record(id, 'failed');
    }
    final sessions = jsonDecode(await log.export('rob'))['sessions'] as List;
    expect(sessions, hasLength(8));
    expect(sessions.last['events'], hasLength(300));
    expect(sessions.last['events'].last['event'], 'failed');
    expect(sessions.last['older_events_truncated'], true);
  });
  test('errors remove signed download URLs and local paths', () {
    final data = FirmwareUpdateLog.errorDetails(StateError(
        'Cannot read https://example.com/fw?token=secret /private/file.bin'));
    expect(data['detail'], isNot(contains('secret')));
    expect(data['detail'], isNot(contains('/private')));
    expect(data['type'], 'StateError');
  });
  test('corrupt storage does not prevent new attempts being logged', () async {
    SharedPreferences.setMockInitialValues(
        {FirmwareUpdateLog.storageKey: 'broken'});
    final log = FirmwareUpdateLog();
    final id = log.start('rob', {});
    log.record(id, 'started');
    expect(await log.export('rob'), contains('started'));
  });
}
