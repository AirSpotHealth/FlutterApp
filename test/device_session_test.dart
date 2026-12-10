import 'dart:async';

import 'package:airspothealth/core/services/device_session.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('concurrent setup shares a subscription and disconnect invalidates it',
      () async {
    final stream = StreamController<List<int>>.broadcast(sync: true);
    final ready = Completer<void>();
    final received = <int>[];
    final session = DeviceSession();
    var attempts = 0;
    Future<bool> connect() =>
        session.connect(stream.stream, (bytes) => received.add(bytes.single),
            (current) async {
          attempts++;
          await ready.future;
          return current();
        });

    final first = connect();
    expect(connect(), same(first));
    stream.add([1]);
    session.disconnect();
    stream.add([2]);
    final second = connect();
    stream.add([3]);
    ready.complete();
    expect(await first, isFalse);
    expect(await second, isTrue);
    expect(received, [1, 3]);
    expect(attempts, 2);
    session.disconnect();
    expect(stream.hasListener, isFalse);
    await stream.close();
  });

  test('a slow surface coalesces snapshots without delaying another surface',
      () async {
    final slow = DeviceSurfaceUpdates();
    final fast = DeviceSurfaceUpdates();
    final unblock = Completer<void>();
    final completed = Completer<void>();
    final order = <int>[];
    slow.enqueue(() async {
      order.add(1);
      await unblock.future;
    });
    slow.enqueue(() async {
      order.add(2);
    });
    slow.enqueue(() async {
      order.add(3);
      completed.complete();
    });
    fast.enqueue(() async {
      order.add(4);
    });
    expect(order, [1, 4]);
    unblock.complete();
    await completed.future;
    expect(order, [1, 4, 3]);
  });
}
