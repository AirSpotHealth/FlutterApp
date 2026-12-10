import 'package:airspothealth/features/factory_test/models/factory_test_models.dart';
import 'package:airspothealth/features/factory_test/widgets/factory_connection_status.dart';
import 'package:airspothealth/features/factory_test/widgets/factory_queue_view.dart';
import 'package:airspothealth/features/factory_test/widgets/factory_test_steps.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  final device = FactoryTestDevice(
      deviceId: 'sensor',
      name: 'AirSpot-Sensor',
      bluetoothDevice: BluetoothDevice.fromId('sensor'),
      rssi: -55);

  testWidgets(
      'the queue shares the device header and supports an embedded view without it',
      (tester) async {
    Future<void> show(FactoryTestDevice device, bool header) =>
        tester.pumpWidget(MaterialApp(
            home: FactoryQueueView(device: device, showHeader: header)));
    await show(device, true);
    expect(find.text('In Queue'), findsOneWidget);
    expect(find.text('Sensor'), findsOneWidget);
    expect(find.text('#1'), findsOneWidget);
    await show(device.copyWith(queuePosition: 2), false);
    expect(find.text('In Queue'), findsNothing);
    expect(find.text('#3'), findsOneWidget);
    expect(find.text('< 5 minutes'), findsOneWidget);
  });

  testWidgets(
      'steps show completed results including failures and gate manual tests and submission',
      (tester) async {
    final taps = <int>[];
    final initial = DeviceFactoryTestState.emptyState(device);
    Future<void> show(DeviceFactoryTestState state) =>
        tester.pumpWidget(MaterialApp(
            home: Scaffold(
                body: FactoryTestSteps(
                    state: state, activeIndex: 0, onSelected: taps.add))));
    await show(initial);
    await tester.tap(find.text('Manual\nTests'));
    await tester.tap(find.text('Submit\nResults'));
    expect(taps, isEmpty);
    final automaticComplete = initial.copyWith(
        automaticTests: AutomaticTestsState(tests: [
      TestResult(testName: 'one', status: DeviceTestStatus.pass),
      TestResult(testName: 'two', status: DeviceTestStatus.fail)
    ], isComplete: true));
    await show(automaticComplete);
    expect(find.text('2/2'), findsOneWidget);
    await tester.tap(find.text('Manual\nTests'));
    await tester.tap(find.text('Submit\nResults'));
    expect(taps, [1]);
    await show(automaticComplete.copyWith(
        manualTests: initial.manualTests.copyWith(isComplete: true)));
    await tester.tap(find.text('Submit\nResults'));
    expect(taps, [1, 2]);
  });

  testWidgets('the connection banner follows the factory phase',
      (tester) async {
    for (final phase in DeviceFactoryTestPhase.values) {
      await tester.pumpWidget(MaterialApp(
          home: Scaffold(
              body: FactoryConnectionStatus(
                  phase: phase, error: 'Disconnected'))));
      final waiting = {
        DeviceFactoryTestPhase.connecting,
        DeviceFactoryTestPhase.enteringFactoryMode,
        DeviceFactoryTestPhase.reconnecting
      }.contains(phase);
      expect(find.byType(CircularProgressIndicator),
          waiting ? findsOneWidget : findsNothing);
      expect(
          find.text('Disconnected'),
          phase == DeviceFactoryTestPhase.error
              ? findsOneWidget
              : findsNothing);
      if (!waiting && phase != DeviceFactoryTestPhase.error) {
        expect(find.byType(Text), findsNothing);
      }
    }
  });
}
