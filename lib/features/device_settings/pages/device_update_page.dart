import 'package:airspothealth/features/app_setup/providers/dev_mode_provider.dart';
import 'package:airspothealth/core/models/device_capabilities.dart';
import 'package:airspothealth/core/models/device_model.dart';
import 'package:airspothealth/features/device_graph/providers/ble_device_provider.dart';
import 'package:airspothealth/core/utils/extensions.dart';
import 'package:airspothealth/core/widgets/app_logo.dart';
import 'package:airspothealth/core/widgets/tappable_widget.dart';
import 'package:airspothealth/features/device_settings/providers/ble_device_version_provider.dart';
import 'package:airspothealth/features/device_settings/providers/firmware_remote_version_provider.dart';
import 'package:airspothealth/features/device_settings/widgets/device_firmware_update_dialog.dart';
import 'package:airspothealth/features/device_settings/widgets/device_settings_name_widget.dart';
import 'package:airspothealth/features/device_settings/widgets/device_settings_scaffold.dart';
import 'package:airspothealth/features/device_settings/widgets/device_version_update_widget.dart';
import '../widgets/firmware_version_row.dart';
import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class DeviceUpdatePage extends ConsumerWidget {
  const DeviceUpdatePage({required this.deviceId, super.key});
  final String deviceId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final model = ref.watch(
        savedDeviceProvider(deviceId).select((device) => device?.deviceModel));
    final caps = DeviceCapabilities.fromModel(model ?? DeviceModel.unknown);
    if (!caps.supportsDeviceUpdate()) {
      return Scaffold(
        appBar: AppBar(
          title: DeviceSettingsNameWidget(
            deviceId: deviceId,
            suffixText: 'Device Update',
          ),
        ),
        body: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            'Over-the-air updates are not available for this device yet. '
            'Firmware is updated with a J-Link programmer (see firmware README).',
            style: Theme.of(context).textTheme.bodyLarge,
          ),
        ),
      );
    }

    const logo = SizedBox(height: 64, child: AppLogo());
    return DeviceSettingsScaffold(
      deviceId: deviceId,
      title: 'Device Update',
      body: RefreshIndicator.adaptive(
        onRefresh: () => ref
            .read(firmwareRemoteVersionProvider(deviceId).notifier)
            .fetchRemoteVersion(),
        child: ListView(padding: const EdgeInsets.all(16), children: [
          if (ref.watch(devModeProvider))
            TappableWidget(
              onTap: () => _pickFirmware(context, ref),
              tapCount: 8,
              child: logo,
            )
          else
            logo,
          const SizedBox(height: 16),
          FirmwareVersionRow(
              label: 'Installed Version: ',
              value:
                  Text(ref.watch(bleDeviceVersionProvider(deviceId)) ?? 'N/A')),
          const SizedBox(height: 16),
          DeviceVersionUpdateWidget(deviceId: deviceId),
        ]),
      ),
    );
  }

  Future<void> _pickFirmware(BuildContext context, WidgetRef ref) async {
    if (!canStartDeviceUpdate(context, ref, deviceId)) return;
    final model = ref.read(savedDeviceProvider(deviceId))?.deviceModel;
    try {
      final result = await FilePicker.pickFiles(
          type: FileType.custom,
          allowedExtensions:
              model == DeviceModel.airspotSlim ? ['zip', 'bin'] : ['zip']);
      if (!context.mounted || !ref.read(devModeProvider)) return;
      if (result == null || result.files.isEmpty) {
        context.showSnackBar('No file selected');
        return;
      }
      final path = result.files.single.path;
      if (path == null) {
        context.showSnackBar(
            'Could not access the selected file. Copy it to On My iPhone first.');
        return;
      }
      if (ref.read(savedDeviceProvider(deviceId))?.deviceModel != model) {
        context.showSnackBar(
            'Device information changed. Choose the firmware file again.');
        return;
      }
      if (!canStartDeviceUpdate(context, ref, deviceId)) return;
      final version = ref.read(bleDeviceVersionProvider(deviceId));
      await showAdaptiveDialog<void>(
          context: context,
          barrierDismissible: false,
          builder: (_) => DeviceFirmwareUpdateDialog.local(
              deviceId: deviceId,
              localFilePath: path,
              currentVersion: version));
    } catch (_) {
      if (context.mounted) {
        context.showSnackBar(
            'Could not open that firmware file. Choose a file stored on your phone and try again.');
      }
    }
  }
}
