import 'dart:async';

/// Tracks one outstanding settling command until its reply, failure, or timeout.
class SettlingRequest {
  Timer? _deadline;

  Future<void> send({
    required Future<bool> Function() write,
    required void Function() onStart,
    required void Function(Object, StackTrace) onError,
  }) async {
    if (_deadline != null) return;
    final deadline = Timer(const Duration(seconds: 8), () {
      _deadline = null;
      onError(
          'Progress unavailable. Reconnect and retry; elapsed phone time is not counted.',
          StackTrace.current);
    });
    _deadline = deadline;
    onStart();
    try {
      if (!await write()) {
        throw StateError('Connect to the device to check progress.');
      }
    } catch (error, stack) {
      // A reply, timeout, or reconnect may have already closed this request.
      if (!identical(deadline, _deadline)) return;
      finish();
      onError(error, stack);
    }
  }

  void finish() {
    _deadline?.cancel();
    _deadline = null;
  }
}
