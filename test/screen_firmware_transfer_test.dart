import 'dart:async';

import 'package:airspothealth/features/device_settings/service/screen_firmware_transfer.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const method = MethodChannel('dev.steenbakker.nordic_dfu/method');
  const event = MethodChannel('dev.steenbakker.nordic_dfu/event');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  for (final fails in [false, true]) {
    test('Screen DFU awaits the native terminal result (fails=$fails)',
        () async {
      final nativeResult = Completer<String>();
      final started = Completer<void>();
      messenger.setMockMethodCallHandler(event, (_) async => null);
      messenger.setMockMethodCallHandler(method, (call) async {
        expect(call.method, 'startDfu');
        expect(call.arguments['address'], 'screen');
        expect(call.arguments['filePath'], 'screen.zip');
        expect(call.arguments['forceDfu'], isFalse);
        started.complete();
        return nativeResult.future;
      });
      addTearDown(() {
        messenger.setMockMethodCallHandler(method, null);
        messenger.setMockMethodCallHandler(event, null);
      });
      var finished = false;
      final transfer =
          transferScreenFirmware('screen', 'screen.zip', (_, message) {})
              .whenComplete(() => finished = true);
      await started.future;
      await Future<void>.delayed(Duration.zero);
      expect(finished, isFalse);
      if (fails) {
        final failed = expectLater(transfer, throwsA(isA<PlatformException>()));
        nativeResult.completeError(PlatformException(code: 'DFU_ABORTED'));
        await failed;
      } else {
        nativeResult.complete('screen');
        await transfer;
      }
      expect(finished, isTrue);
    });
  }
}
