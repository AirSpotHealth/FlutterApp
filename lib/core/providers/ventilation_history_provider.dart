import 'package:airspothealth/core/models/ventilation_event.dart';
import 'package:airspothealth/core/services/isar_service.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:isar_plus/isar_plus.dart';

part 'ventilation_history_provider.g.dart';

/// Bumped by the coordinator whenever an event is written, so history pages
/// rebuild without polling.
@Riverpod(keepAlive: true)
class VentilationHistoryVersion extends _$VentilationHistoryVersion {
  @override
  int build() => 0;

  void increment() => state++;
}

/// All ventilation events for a device, newest first.
@riverpod
List<VentilationEvent> ventilationHistory(Ref ref, String deviceId) {
  ref.watch(ventilationHistoryVersionProvider);
  return IsarService().read<List<VentilationEvent>>((isar) => isar
      .ventilationEvents
      .where()
      .deviceIdEqualTo(deviceId)
      .sortByStartedAtDesc()
      .findAll());
}

/// One event by id.
@riverpod
VentilationEvent? ventilationEvent(Ref ref, String eventId) {
  ref.watch(ventilationHistoryVersionProvider);
  return IsarService()
      .read<VentilationEvent?>((isar) => isar.ventilationEvents.get(eventId));
}
