import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:airspothealth/core/utils/user_facing_error.dart';

/// Local support history survives app restarts and requires no BLE connection.
/// Never records firmware URLs, file contents, credentials, or sensor history.
class FirmwareUpdateLog {
  static final instance = FirmwareUpdateLog();
  static const storageKey = 'firmware_update_log_v1';
  static const maxSessions = 8;
  static const maxEvents = 300;
  Future<void> _pending = Future.value();

  String start(String deviceId, Map<String, Object?> metadata) {
    final id = DateTime.now().toUtc().microsecondsSinceEpoch.toString();
    _enqueue((sessions) {
      sessions.add(<String, dynamic>{
        'id': id,
        'device_id': deviceId,
        'started_at': DateTime.now().toUtc().toIso8601String(),
        'metadata': metadata,
        'events': <dynamic>[],
      });
      if (sessions.length > maxSessions) {
        sessions.removeRange(0, sessions.length - maxSessions);
      }
    });
    return id;
  }

  void record(String id, String event, [Map<String, Object?> data = const {}]) {
    _enqueue((sessions) {
      final session = sessions.where((s) => s['id'] == id).firstOrNull;
      if (session == null) return;
      final events = session['events'] as List;
      events.add({
        'at': DateTime.now().toUtc().toIso8601String(),
        'event': event,
        ...data
      });
      if (events.length > maxEvents) {
        events.removeRange(0, events.length - maxEvents);
        session['older_events_truncated'] = true;
      }
    });
  }

  static Map<String, Object?> errorDetails(Object error) {
    final cause = error is UserFacingError ? error.cause ?? error : error;
    var detail = cause
        .toString()
        .replaceAll(RegExp(r'https?://\S+'), '[URL omitted]')
        .replaceAll(RegExp(r'/(?:Users|private|var|tmp|data|storage)/\S+'),
            '[path omitted]');
    if (detail.length > 1000) detail = detail.substring(0, 1000);
    return {'type': cause.runtimeType.toString(), 'detail': detail};
  }

  List<Map<String, dynamic>> _read(SharedPreferences prefs) {
    try {
      final raw = jsonDecode(prefs.getString(storageKey) ?? '[]') as List;
      return raw.map((s) => Map<String, dynamic>.from(s as Map)).toList();
    } catch (_) {
      return [];
    }
  }

  void _enqueue(void Function(List<Map<String, dynamic>>) edit) {
    _pending = _pending.then((_) async {
      final prefs = await SharedPreferences.getInstance();
      final sessions = _read(prefs);
      edit(sessions);
      await prefs.setString(storageKey, jsonEncode(sessions));
    }).catchError((Object _) {
      // Diagnostic storage must never interrupt a firmware transfer.
    });
  }

  Future<String> export([String? deviceId]) async {
    await _pending;
    final sessions = _read(await SharedPreferences.getInstance())
        .where(
            (session) => deviceId == null || session['device_id'] == deviceId)
        .toList();
    if (sessions.isEmpty) {
      throw StateError('No update logs saved for this device yet.');
    }
    return const JsonEncoder.withIndent('  ').convert({
      'schema': 1,
      'exported_at': DateTime.now().toUtc().toIso8601String(),
      'sessions': sessions,
    });
  }
}
