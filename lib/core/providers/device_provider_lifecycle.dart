import 'dart:async';
import 'package:riverpod_annotation/riverpod_annotation.dart';

/// Hardware operations decide which commands can be retried.
Duration? deviceProviderRetry(int attempt, Object error) => null;

void Function() pollWhileObserved(
    Ref ref, Duration interval, Future<void> Function() poll) {
  Timer? timer;
  var active = true;
  void tick() {
    if (active && ref.mounted && !ref.isPaused) unawaited(poll());
  }

  void start() {
    if (!active) return;
    timer?.cancel();
    timer = Timer.periodic(interval, (_) => tick());
  }

  scheduleMicrotask(tick);
  start();
  ref.onCancel(() => timer?.cancel());
  ref.onResume(start);
  void stop() {
    active = false;
    timer?.cancel();
  }

  ref.onDispose(stop);
  return stop;
}
