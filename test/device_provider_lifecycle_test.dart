import 'package:airspothealth/core/providers/device_provider_lifecycle.dart';
import 'package:airspothealth/features/devices/providers/device_battery_level_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('a hidden route suspends polling and disposal releases it',
      (tester) async {
    final container = ProviderContainer(retry: deviceProviderRetry);
    addTearDown(container.dispose);
    var count = 0;
    final poller = Provider.autoDispose<void>((ref) {
      pollWhileObserved(ref, const Duration(seconds: 1), () async {
        count++;
      });
    });
    final sub = container.listen(poller, (_, next) {});
    await tester.pump();
    expect(count, 1);
    sub.pause();
    await tester.pump(const Duration(seconds: 4));
    expect(count, 1);
    sub.resume();
    await tester.pump(const Duration(seconds: 1));
    expect(count, 2);
    sub.close();
    await tester.pump(const Duration(seconds: 4));
    expect(count, 2);
    expect(container.read(poller.exists), isFalse);
  });

  testWidgets(
      'provider failures do not replay actions and equal battery events are filtered',
      (tester) async {
    final container = ProviderContainer(retry: deviceProviderRetry);
    addTearDown(container.dispose);
    var attempts = 0;
    final failed = FutureProvider<void>((ref) async {
      attempts++;
      throw StateError('operation failed');
    });
    final failedSub = container.listen(failed, (_, next) {});
    await expectLater(container.read(failed.future), throwsStateError);
    await tester.pump(const Duration(seconds: 30));
    expect(attempts, 1);
    failedSub.close();

    var changes = 0;
    final battery = deviceBatteryLevelProvider('screen');
    final sub = container.listen(battery, (_, next) => changes++);
    final notifier = container.read(battery.notifier);
    notifier.updateBatteryLevel(const BatteryState(85, false));
    notifier.updateBatteryLevel(const BatteryState(85, false));
    expect(changes, 1);
    sub.close();
  });
}
