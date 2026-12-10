import 'package:airspothealth/core/widgets/device_model_badge.dart';
import 'package:airspothealth/features/device_settings/widgets/initial_settling_notice.dart';
import 'package:airspothealth/features/device_settings/widgets/sensor_error_banner.dart';
import 'package:airspothealth/core/models/ble_device.dart';
import 'package:airspothealth/core/models/device_model.dart';
import 'package:airspothealth/core/router/route_names.dart';
import 'package:airspothealth/core/theme/app_colors.dart';
import 'package:airspothealth/core/utils/assets.dart';
import 'package:airspothealth/core/utils/extensions.dart';
import 'package:airspothealth/core/widgets/app_bottomsheet.dart';
import 'package:airspothealth/core/widgets/button.dart';
import 'package:airspothealth/core/widgets/sync_status_indicator.dart';
import 'package:airspothealth/features/add_device/providers/ble_device_connection_provider.dart';
import 'package:airspothealth/features/add_device/providers/ble_search_results_provider.dart';
import 'package:airspothealth/features/device_settings/models/remote_version.dart';
import 'package:airspothealth/features/device_settings/providers/device_forget_status_provider.dart';
import 'package:airspothealth/features/device_settings/providers/firmware_remote_version_provider.dart';
import 'package:airspothealth/features/devices/widgets/device_alias_editor.dart';
import 'package:airspothealth/features/devices/widgets/device_connect_button.dart';
import 'package:airspothealth/features/devices/widgets/device_battery_level_widget.dart';
import 'package:airspothealth/features/devices/widgets/device_value_refresh_widget.dart';
import 'package:airspothealth/features/devices/widgets/device_value_widget.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:go_router/go_router.dart';

class BleDeviceWidget extends ConsumerWidget {
  const BleDeviceWidget({required this.bleDevice, super.key});

  final BleDevice bleDevice;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final BluetoothBondState deviceConnectionState =
        ref.watch(bleDeviceConnectionProvider(bleDevice.deviceId));

    final AsyncValue<RemoteVersion?> remoteVersion =
        ref.watch(firmwareRemoteVersionProvider(bleDevice.deviceId));

    final bool deviceConnected =
        deviceConnectionState == BluetoothBondState.bonded;

    return GestureDetector(
      onLongPress: () => _showForgetDeviceSheet(ref, bleDevice.deviceId),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: deviceConnected
                ? AppColors.primaryColor
                : AppColors.neutralGrey,
            width: 1,
          ),
          boxShadow: [
            if (deviceConnected)
              BoxShadow(
                color: AppColors.primaryColor.withValues(alpha: 0.2),
                blurRadius: 10,
                offset: const Offset(0, 2),
              ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (deviceConnected)
              Row(children: _getConnectedWidgets(ref))
            else
              _DisconnectedDeviceRow(deviceId: bleDevice.deviceId),
            _buildDeviceInfoRow(context, ref, deviceConnected, remoteVersion),
            if (deviceConnected) ...[
              const SizedBox(height: 16),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  const SizedBox(width: 8),
                  DeviceBatteryLevelWidget(deviceId: bleDevice.deviceId),
                  Expanded(
                      child: Align(
                          alignment: Alignment.center,
                          child:
                              DeviceValueWidget(deviceId: bleDevice.deviceId))),
                  DeviceValueRefreshWidget(deviceId: bleDevice.deviceId),
                  const SizedBox(width: 8),
                ],
              ),
              InitialSettlingNotice(deviceId: bleDevice.deviceId),
              SensorErrorBanner(
                deviceId: bleDevice.deviceId,
                firmware: bleDevice.firmwareVersion,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildDeviceInfoRow(BuildContext context, WidgetRef ref,
      bool deviceConnected, AsyncValue<RemoteVersion?> remoteVersion) {
    final bool isSlim = bleDevice.deviceModel == DeviceModel.airspotSlim;
    final String displayName = deviceConnected
        ? bleDevice.name
        : (bleDevice.alias == null || bleDevice.alias == "Airspot")
            ? bleDevice.name
            : bleDevice.alias!;

    return Row(
      children: [
        Flexible(
            child: Text(displayName,
                style: context.textTheme.labelLarge,
                overflow: TextOverflow.ellipsis)),
        if (isSlim) ...const [SizedBox(width: 6), SlimDeviceBadge()],
        if (deviceConnected &&
            remoteVersion is AsyncData<RemoteVersion?> &&
            remoteVersion.value != null &&
            remoteVersion.value!
                .isVersionGreaterThanCurrentVersion(bleDevice.firmwareVersion))
          Expanded(
            child: GestureDetector(
              onTap: () {
                context.pushNamed(
                  RouteNames.deviceUpdate,
                  pathParameters: {'deviceId': bleDevice.deviceId},
                );
              },
              child: Text(
                'Tap to update firmware',
                style: context.textTheme.labelLarge?.copyWith(
                  color: AppColors.brandColorRed,
                ),
                textAlign: TextAlign.end,
              ),
            ),
          ),
      ],
    );
  }

  void _showForgetDeviceSheet(WidgetRef ref, String deviceId) {
    showModalBottomSheet(
      context: ref.context,
      builder: (context) => Consumer(builder: (context, sheetRef, _) {
        final status = sheetRef.watch(deviceForgetStatusProvider(deviceId));
        return AppBottomSheet(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Forget Device',
                    style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 12),
                const Text(
                    'Remove this device and its saved readings from this phone? You can add it again later.'),
                const SizedBox(height: 16),
                if (status.hasError) ...[
                  Text(forgetDeviceErrorMessage(status.error),
                      style: TextStyle(color: AppColors.brandColorRed)),
                  const SizedBox(height: 12),
                ],
                Button(
                  backgroundColor: AppColors.brandColorRed,
                  loading: status.isLoading,
                  label: 'Forget Device',
                  onPressed: () async {
                    final removed = await sheetRef
                        .read(deviceForgetStatusProvider(deviceId).notifier)
                        .forget();
                    if (removed && context.mounted) Navigator.of(context).pop();
                  },
                ),
              ],
            ),
          ),
        );
      }),
    );
  }

  List<Widget> _getConnectedWidgets(WidgetRef ref) {
    return [
      GestureDetector(
        onTap: () =>
            _showDeviceAliasDialog(ref, bleDevice.deviceId, bleDevice.alias),
        child: const FaIcon(
          FontAwesomeIcons.solidPenToSquare,
          color: AppColors.primaryColor,
          size: 16,
        ),
      ),
      const SizedBox(width: 6),
      Expanded(
        child: Text(
          bleDevice.alias ?? 'No Nickname',
          style: ref.context.textTheme.labelLarge?.copyWith(
            color: bleDevice.alias == null
                ? AppColors.neutralGrey
                : AppColors.textSecondary,
          ),
        ),
      ),
      Text(
        'connected',
        style: ref.context.textTheme.labelLarge
            ?.copyWith(color: AppColors.brandColorGreen),
      ),
      const SizedBox(width: 6),
      SyncStatusIndicator(deviceId: bleDevice.deviceId, size: 18),
      const SizedBox(width: 8),
      GestureDetector(
        onTap: () => ref.context.pushNamed(
          RouteNames.deviceGraph,
          pathParameters: {'deviceId': bleDevice.deviceId},
        ),
        child: Image.asset(
          Assets.deviceGraph,
          width: 28,
          errorBuilder: (context, error, stackTrace) {
            return const Icon(
              Icons.line_axis,
              size: 28,
            );
          },
        ),
      ),
      const SizedBox(width: 12),
      GestureDetector(
        onTap: () => ref.context.pushNamed(
          RouteNames.deviceSettings,
          pathParameters: {'deviceId': bleDevice.deviceId},
        ),
        child: Image.asset(
          Assets.deviceSettings,
          width: 28,
          errorBuilder: (context, error, stackTrace) {
            return const Icon(
              Icons.settings,
              size: 28,
            );
          },
        ),
      ),
      const SizedBox(width: 8),
    ];
  }

  void _showDeviceAliasDialog(WidgetRef ref, String deviceId, String? alias) {
    showModalBottomSheet(
      context: ref.context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => DeviceAliasEditor(
        deviceId: deviceId,
        currentAlias: alias,
      ),
    );
  }
}

class _DisconnectedDeviceRow extends ConsumerWidget {
  const _DisconnectedDeviceRow({required this.deviceId});
  final String deviceId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final available = ref.watch(bluetoothSearchResultsProvider.select(
      (scan) => scan.$2.any((device) => device.remoteId.str == deviceId),
    ));
    return Row(children: [
      Expanded(
          child: Text(available ? 'Not Connected' : 'Unavailable',
              style: TextStyle(color: AppColors.neutralGrey))),
      DeviceConnectButton(deviceId: deviceId, showConnectingLabel: true),
    ]);
  }
}
