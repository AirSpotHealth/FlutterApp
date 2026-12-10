import 'package:airspothealth/core/theme/app_colors.dart';
import 'package:airspothealth/core/utils/extensions.dart';
import 'package:airspothealth/core/widgets/button.dart';
import 'package:airspothealth/features/device_settings/models/remote_version.dart';
import 'package:airspothealth/features/device_settings/providers/ble_device_version_provider.dart';
import 'package:airspothealth/features/device_settings/providers/firmware_remote_version_provider.dart';
import 'package:airspothealth/features/device_settings/widgets/device_firmware_update_dialog.dart';
import 'package:airspothealth/features/devices/providers/device_battery_level_provider.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:airspothealth/features/device_settings/service/firmware_update_error.dart';
import 'package:airspothealth/core/models/device_model.dart';
import 'package:airspothealth/core/providers/ble_saved_devices_provider.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class DeviceVersionUpdateWidget extends ConsumerWidget {
  const DeviceVersionUpdateWidget({required this.deviceId, super.key});

  final String deviceId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(firmwareRemoteVersionProvider(deviceId), (oldState, newState) {
      if (newState is AsyncError) {
        context.showSnackBar(
            'Could not check the firmware version. Reconnect to your device and try again.');
        return;
      }
    });

    final AsyncValue<RemoteVersion?> remoteVersion =
        ref.watch(firmwareRemoteVersionProvider(deviceId));

    final String? currentVersion = ref.read(bleDeviceVersionProvider(deviceId));

    return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.grey.shade200,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            const Text('Latest Version: '),
            const Spacer(),
            remoteVersion.when(
              data: (version) => Text(
                remoteVersion.value?.versionName ?? 'N/A',
                style: const TextStyle(
                  color: AppColors.brandColorAmber,
                  fontWeight: FontWeight.bold,
                ),
              ),
              loading: () => const CupertinoActivityIndicator(),
              error: (error, stackTrace) => IconButton(
                icon: const Icon(Icons.refresh),
                onPressed: () => ref
                    .read(firmwareRemoteVersionProvider(deviceId).notifier)
                    .fetchRemoteVersion(),
              ),
            ),
            if (remoteVersion.valueOrNull
                    ?.isVersionGreaterThanCurrentVersion(currentVersion) ??
                false) ...[
              const SizedBox(width: 16),
              Button(
                wrapWidth: true,
                onPressed: () {
                  final blocker = updateBatteryBlocker(
                      ref.read(deviceBatteryLevelProvider(deviceId)),
                      slim: ref
                              .read(bleSavedDevicesProvider.notifier)
                              .getDeviceById(deviceId)
                              ?.deviceModel ==
                          DeviceModel.airspotSlim);
                  if (blocker != null) {
                    context.showSnackBar(blocker);
                    return;
                  }

                  _showUpdateDialog(
                      context, remoteVersion.valueOrNull!, currentVersion);
                },
                label: 'Update',
              ),
            ]
          ],
        ));
  }

  void _showUpdateDialog(BuildContext context, RemoteVersion remoteVersion,
      String? currentVersion) {
    showAdaptiveDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => DeviceFirmwareUpdateDialog(
        deviceId: deviceId,
        remoteVersion: remoteVersion,
        currentVersion: currentVersion,
      ),
    );
  }
}
