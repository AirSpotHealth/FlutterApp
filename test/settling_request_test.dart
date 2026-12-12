import 'dart:async';
import 'package:airspothealth/features/device_settings/providers/settling_request.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
      'Slim ignores duplicate writes and late failures from an earlier connection',
      (tester) async {
    final request = SettlingRequest();
    addTearDown(request.finish);
    final writes = <Completer<bool>>[];
    final errors = <Object>[];
    Future<void> send() => request.send(
        write: () {
          final pending = Completer<bool>();
          writes.add(pending);
          return pending.future;
        },
        onStart: () {},
        onError: (e, _) => errors.add(e));
    final first = send();
    await send();
    expect(writes, hasLength(1));
    request.finish();
    final second = send();
    writes.first.complete(false);
    await first;
    expect(errors, isEmpty);
    await send();
    expect(writes, hasLength(2));
    writes.last.complete(true);
    await second;
    await tester.pump(const Duration(seconds: 7));
    expect(errors, isEmpty);
    await tester.pump(const Duration(seconds: 1));
    expect(errors.single.toString(), contains('Reconnect'));
    final third = send();
    request.finish();
    writes.last.completeError(StateError('stale'));
    await third;
    await tester.pump(const Duration(seconds: 8));
    expect(errors, hasLength(1));
  });
}
