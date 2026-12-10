import 'package:airspothealth/core/providers/isar_service_provider.dart';
import 'package:airspothealth/core/models/ventilation_event.dart';
import 'package:airspothealth/core/services/isar_service.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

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
  return ref.watch(isarServiceProvider).ventilationHistory(deviceId);
}

/// One event by id.
@riverpod
VentilationEvent? ventilationEvent(Ref ref, String eventId) {
  ref.watch(ventilationHistoryVersionProvider);
  return ref.watch(isarServiceProvider).ventilationEvent(eventId);
}
