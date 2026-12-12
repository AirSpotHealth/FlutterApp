import 'package:airspothealth/core/models/ble_device.dart';
import 'package:airspothealth/core/models/device_model.dart';
import 'package:airspothealth/core/models/device_settings.dart';
import 'package:airspothealth/core/providers/device_settings_provider.dart';
import 'package:airspothealth/features/app_setup/providers/dev_mode_provider.dart';
import 'package:airspothealth/features/device_graph/providers/ble_device_provider.dart';
import 'package:airspothealth/features/device_settings/pages/advanced_device_settings_page.dart';
import 'package:airspothealth/features/device_settings/widgets/device_developer_settings.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  for (final model in [DeviceModel.airspotScreen, DeviceModel.airspotSlim]) {
    for (final devMode in [false, true]) {
      testWidgets('${model.name} advanced controls, developer mode $devMode',
          (tester) async {
        const id = 'test-device';
        await tester.binding.setSurfaceSize(const Size(390, 1950));
        addTearDown(() => tester.binding.setSurfaceSize(null));
        await tester.pumpWidget(ProviderScope(
            overrides: [
              savedDeviceProvider(id).overrideWithValue(BleDevice(
                  name: 'AirSpot',
                  deviceId: id,
                  address: id,
                  platform: 'ios',
                  deviceModelValue: model.index)),
              deviceSettingsProvider(id)
                  .overrideWithValue(DeviceSettings(deviceId: id)),
              devModeProvider.overrideWithValue(devMode),
            ],
            child: const MaterialApp(
                home: AdvancedDeviceSettingsPage(deviceId: id))));
        final slim = model == DeviceModel.airspotSlim;
        expect(find.textContaining(slim ? 'measurement mode' : 'reading rate'),
            findsOneWidget);
        expect(find.text('Export Diagnostics'),
            slim && devMode ? findsOneWidget : findsNothing);
        expect(find.text('Share update log'),
            devMode ? findsOneWidget : findsNothing);
        expect(find.text('Factory Reset'), findsOneWidget);
        expect(find.text('Charging notifications'), findsOneWidget);
        expect(find.byType(DeviceDeveloperSettings),
            devMode ? findsOneWidget : findsNothing);
        expect(find.byTooltip('Device log'),
            devMode ? findsOneWidget : findsNothing);
        expect(tester.takeException(), isNull);
      }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));
    }
  }
}
