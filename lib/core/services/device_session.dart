import 'dart:async';

/// Owns the receive subscription for one physical connection. A reconnect gets
/// a new generation, so completion of an older GATT setup cannot resume it.
class DeviceSession {
  StreamSubscription<List<int>>? _packets;
  Future<bool>? _setup;
  int _generation = 0;

  Future<bool> connect(
      Stream<List<int>> packets,
      void Function(List<int>) receive,
      Future<bool> Function(bool Function()) setup) {
    if (_setup != null) return _setup!;
    final generation = _generation;
    bool current() => generation == _generation;
    _packets ??= packets.listen((data) {
      if (current()) receive(data);
    });
    // Keep the successful setup until disconnect. OS connection callbacks and
    // update recovery may both observe the same established connection.
    return _setup = Future.sync(() => setup(current)).then((ready) {
      if (!ready && current()) _setup = null;
      return ready && current();
    }, onError: (Object error, StackTrace stack) {
      if (current()) _setup = null;
      Error.throwWithStackTrace(error, stack);
    });
  }

  /// Bluetooth may finish a write after this connection has already ended.
  Future<bool> write(Future<bool> Function() send) async {
    final generation = _generation;
    final sent = await send();
    return sent && generation == _generation;
  }

  void disconnect() {
    _generation++;
    _setup = null;
    _packets?.cancel();
    _packets = null;
  }
}

/// One pending display update per surface. A slower native renderer can skip
/// intermediate snapshots while persistence and alert evaluation see every sample.
class DeviceSurfaceUpdates {
  Future<void> Function()? _pending;
  Completer<void>? _draining;

  void enqueue(Future<void> Function() update) {
    _pending = update;
    if (_draining == null) unawaited(_drain());
  }

  Future<void> cancelPending() {
    _pending = null;
    return _draining?.future ?? Future<void>.value();
  }

  Future<void> _drain() async {
    final done = _draining = Completer<void>();
    try {
      while (_pending != null) {
        final next = _pending!;
        _pending = null;
        try {
          await next();
        } catch (error, stack) {
          Zone.current.print('Device surface update failed: $error\n$stack');
        }
      }
    } finally {
      _draining = null;
      done.complete();
    }
  }
}
