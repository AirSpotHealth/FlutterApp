import 'package:airspothealth/core/models/device_model.dart';
import 'package:airspothealth/core/widgets/tappable_widget.dart';
import 'package:airspothealth/features/device_settings/pages/device_update_page.dart';
import 'package:airspothealth/features/device_settings/providers/firmware_remote_version_provider.dart';
import 'package:airspothealth/core/models/app_notification_preferences.dart';
import 'package:airspothealth/core/models/ble_device.dart';
import 'package:airspothealth/core/providers/app_notification_preferences_provider.dart';
import 'package:airspothealth/core/router/app_router.dart';
import 'package:airspothealth/core/router/route_names.dart';
import 'package:airspothealth/features/app_setup/app_setup_page.dart';
import 'package:airspothealth/features/app_setup/providers/dev_mode_provider.dart';
import 'package:airspothealth/features/device_graph/providers/ble_device_provider.dart';
import 'package:airspothealth/features/device_settings/models/progress_model.dart';
import 'package:airspothealth/features/device_settings/providers/device_factory_reset_provider.dart';
import 'package:airspothealth/features/device_settings/providers/dfu_update_provider.dart';
import 'package:airspothealth/features/device_settings/widgets/device_firmware_update_dialog.dart';
import 'package:airspothealth/features/device_settings/widgets/factory_reset_widget.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  const id = 'desk';
  for (final devMode in [false, true]) {
    final visible = devMode ? findsOneWidget : findsNothing;
    testWidgets('App Settings and recovery dialogs, developer mode $devMode',
        (tester) async {
      final container = ProviderContainer(overrides: [
        devModeProvider.overrideWithValue(devMode),
        appNotificationPreferencesProvider
            .overrideWithValue(const AppNotificationPreferences()),
        savedDeviceProvider(id).overrideWithValue(
          BleDevice(deviceId: id, address: id, name: 'Desk', platform: 'ios'),
        ),
        dfuUpdateProvider.overrideWithBuild(
            (_, __) => const AsyncFailure<String?>('Update interrupted')),
        deviceFactoryResetProvider(id)
            .overrideWithValue(const AsyncFailure<bool>('Reset interrupted')),
      ]);
      addTearDown(container.dispose);
      Future<void> show(Widget page) =>
          tester.pumpWidget(UncontrolledProviderScope(
              container: container,
              child: MaterialApp(home: Scaffold(body: page))));
      await show(const AppSetupPage());
      expect(find.text('Report an Issue'), findsOneWidget);
      expect(find.text('Share update log'), visible);

      await show(const DeviceFirmwareUpdateDialog(
          deviceId: id, remoteVersion: null, currentVersion: '0.22.9'));
      expect(find.byType(FirmwareUpdateFailureNotice), findsOneWidget);
      expect(find.text('Share update log'), visible);

      await show(const FactoryResetWidget(deviceId: id));
      await tester.tap(find.text('Factory Reset'));
      await tester.pumpAndSettle();
      expect(find.text('Reset interrupted'), findsOneWidget);
      expect(find.text('Share update log'), visible);
    });

    testWidgets('Local firmware picker, developer mode $devMode',
        (tester) async {
      await tester.pumpWidget(ProviderScope(
        overrides: [
          devModeProvider.overrideWithValue(devMode),
          savedDeviceProvider(id).overrideWithValue(BleDevice(
              deviceId: id,
              address: id,
              name: 'Desk',
              platform: 'ios',
              deviceModelValue: DeviceModel.airspotSlim.index)),
          firmwareRemoteVersionProvider(id)
              .overrideWithBuild((_, __) async => null),
        ],
        child: const MaterialApp(home: DeviceUpdatePage(deviceId: id)),
      ));
      await tester.pumpAndSettle();
      expect(find.text('None available'), findsOneWidget);
      expect(find.byType(TappableWidget), visible);
    });

    testWidgets('Direct developer routes, developer mode $devMode',
        (tester) async {
      await tester.pumpWidget(ProviderScope(
          overrides: [devModeProvider.overrideWithValue(devMode)],
          child: const SizedBox()));
      final context = tester.element(find.byType(SizedBox));
      final config = AppRouter.router.configuration;
      for (final name in [
        RouteNames.factoryTest,
        RouteNames.dataLog,
        RouteNames.sensorConfiguration
      ]) {
        final params = name == RouteNames.factoryTest
            ? <String, String>{}
            : {'deviceId': id};
        final location = config.namedLocation(name, pathParameters: params);
        final matches = config.findMatch(Uri.parse(location));
        final match = matches.last;
        final target = await match.route.redirect!(
            context, match.buildState(config, matches, metadata: const {}));
        expect(target,
            devMode ? isNull : equals(params.isEmpty ? '/' : '/devices/desk'),
            reason: location);
      }
    });
  }
}
