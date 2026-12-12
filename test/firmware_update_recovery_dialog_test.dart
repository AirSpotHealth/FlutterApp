import 'package:airspothealth/core/theme/app_theme.dart';
import 'package:airspothealth/features/app_setup/providers/dev_mode_provider.dart';
import 'package:airspothealth/features/device_settings/models/progress_model.dart';
import 'package:airspothealth/features/device_settings/models/remote_version.dart';
import 'package:airspothealth/features/device_settings/providers/dfu_update_provider.dart';
import 'package:airspothealth/features/device_settings/service/slim_dfu_service.dart';
import 'package:airspothealth/features/device_settings/widgets/device_firmware_update_dialog.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class RecoveryNotifier extends DfuUpdateNotifier {
  int checks = 0;
  int uploads = 0;
  @override
  AsyncProgressValue<String?> build() =>
      const AsyncFailure(SlimDfuException(SlimDfuFailure.unavailable));
  @override
  bool canRecheck(String deviceId) => state is AsyncFailure;
  @override
  Future<void> recheckInstallation(String deviceId) async {
    checks++;
    state = const AsyncInProgress(0, message: 'Reconnecting to Slim...');
  }

  @override
  Future<void> updateFirmware(
      {required String url,
      required String deviceId,
      bool isLocal = false,
      RemoteVersion? release}) async {
    uploads++;
  }
}

void main() {
  testWidgets('uncertain update can recheck without upload and can close',
      (tester) async {
    tester.view.physicalSize = const Size(320, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    late RecoveryNotifier notifier;
    await tester.pumpWidget(ProviderScope(
      overrides: [
        devModeProvider.overrideWithValue(false),
        dfuUpdateProvider.overrideWith(() => notifier = RecoveryNotifier())
      ],
      child: MaterialApp(
        theme: AppTheme.theme,
        builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: TextScaler.linear(1.5)),
            child: child!),
        home: Scaffold(
            body: Builder(
                builder: (context) => TextButton(
                    onPressed: () => showDialog<void>(
                        context: context,
                        builder: (_) => DeviceFirmwareUpdateDialog(
                            deviceId: 'slim',
                            currentVersion: '0.20.1',
                            remoteVersion: RemoteVersion(
                                id: 'test',
                                versionName: '0.22.2',
                                availableFor: 'all',
                                isActive: true,
                                fileUrl: 'https://example.com/image.bin',
                                requireErase: false,
                                changeLog: 'Long release notes'))),
                    child: const Text('Open')))),
      ),
    ));
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    expect(find.text('Update could not be confirmed'), findsOneWidget);
    expect(find.text('Share update log'), findsNothing);
    expect(find.text('Long release notes'), findsNothing);
    expect(find.text('Try again'), findsNothing);
    await tester.ensureVisible(find.text('Close'));
    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();
    expect(find.byType(DeviceFirmwareUpdateDialog), findsNothing);
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Reconnect and check'));
    await tester.tap(find.text('Reconnect and check'));
    await tester.pump();
    expect(notifier.checks, 1);
    expect(notifier.uploads, 0);
    expect(find.text('Reconnecting to Slim...'), findsOneWidget);
    expect(find.text('Reconnect and check'), findsNothing);
    expect(tester.takeException(), null);
    await tester.pumpWidget(const SizedBox());
  });
}
