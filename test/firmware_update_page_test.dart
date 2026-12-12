import 'package:airspothealth/features/app_setup/providers/dev_mode_provider.dart';
import 'package:airspothealth/core/models/ble_device.dart';
import 'package:airspothealth/core/models/device_model.dart';
import 'package:airspothealth/core/providers/ble_saved_devices_provider.dart';
import 'package:airspothealth/features/device_settings/models/remote_version.dart';
import 'package:airspothealth/features/device_settings/pages/device_update_page.dart';
import 'package:airspothealth/features/device_settings/providers/firmware_remote_version_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'hosted_firmware_test.dart' show metadata;

class _Devices extends BleSavedDevicesNotifier {
  @override
  List<BleDevice> build() => [
        BleDevice(
            deviceId: 'unit',
            name: 'Test Slim',
            address: 'unit',
            platform: 'ios',
            deviceModelValue: DeviceModel.airspotSlim.index,
            firmwareVersion: '0.14.5')
      ];
  void reportVersion(String version) =>
      state = [state.single.copyWith(firmwareVersion: version)];
}

void main() {
  testWidgets(
      'Slim offers the newer release once and reacts to a new installed version',
      (tester) async {
    var fetches = 0;
    final container = ProviderContainer(overrides: [
      devModeProvider.overrideWithValue(false),
      bleSavedDevicesProvider.overrideWith(_Devices.new),
      firmwareRemoteVersionProvider('unit').overrideWithBuild((ref, _) async {
        fetches++;
        return RemoteVersion.fromJson(metadata());
      }),
    ]);
    addTearDown(container.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: DeviceUpdatePage(deviceId: 'unit'))));
    await tester.pumpAndSettle();
    expect(find.text('0.14.5'), findsOneWidget);
    expect(find.text('Update'), findsOneWidget);
    expect(fetches, 1);
    (container.read(bleSavedDevicesProvider.notifier) as _Devices)
        .reportVersion('0.14.6');
    await tester.pumpAndSettle();
    expect(find.text('0.14.6'), findsNWidgets(2));
    expect(find.text('Update'), findsNothing);
    expect(fetches, 1);
    await tester
        .widget<RefreshIndicator>(find.byType(RefreshIndicator))
        .onRefresh();
    await tester.pumpAndSettle();
    expect(fetches, 2);
  });
  test(
      'Screen update compares major, minor, then patch and accepts legacy short versions',
      () {
    final release = RemoteVersion.fromJson(metadata(model: 'screen'))
        .copyWith(versionName: '3.1');
    expect(release.isVersionGreaterThanCurrentVersion('4.0.0'), isFalse);
    expect(release.isVersionGreaterThanCurrentVersion('3.1.0'), isFalse);
    expect(release.isVersionGreaterThanCurrentVersion('3.0.9'), isTrue);
  });
}
