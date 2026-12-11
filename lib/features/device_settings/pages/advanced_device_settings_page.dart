import 'package:airspothealth/core/models/device_capabilities.dart';
import 'package:airspothealth/core/models/device_model.dart';
import 'package:airspothealth/core/providers/ble_device_communication_provider.dart';
import 'package:airspothealth/core/providers/device_settings_provider.dart';
import 'package:airspothealth/core/router/route_names.dart';
import 'package:airspothealth/core/services/notification_service.dart';
import 'package:airspothealth/core/utils/assets.dart';
import 'package:airspothealth/core/utils/device_cmd_utils.dart';
import 'package:airspothealth/features/app_setup/providers/dev_mode_provider.dart';
import 'package:airspothealth/features/device_graph/providers/ble_device_provider.dart';
import 'package:airspothealth/features/device_settings/widgets/disconnect_device_widget.dart';
import 'package:airspothealth/features/device_settings/widgets/erase_device_record_widget.dart';
import 'package:airspothealth/features/device_settings/widgets/factory_reset_widget.dart';
import 'package:airspothealth/features/device_settings/widgets/firmware_update_log_share.dart';
import 'package:airspothealth/features/device_settings/widgets/forget_device_widget.dart';
import 'package:airspothealth/features/device_settings/widgets/power_off_device_widget.dart';
import 'package:airspothealth/features/device_settings/widgets/restart_device_action.dart';
import 'package:airspothealth/features/device_settings/widgets/slim_diagnostics_export.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../models/setting_item.dart';
import '../widgets/connected_setting_link.dart';
import '../widgets/device_developer_settings.dart';
import '../widgets/power_mode_setting_widget.dart';
import '../widgets/setting_switch_row.dart';

class AdvancedDeviceSettingsPage extends ConsumerWidget {
  const AdvancedDeviceSettingsPage({required this.deviceId, super.key});
  final String deviceId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final device = ref.watch(savedDeviceProvider(deviceId));
    final devMode = ref.watch(devModeProvider);
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(title: const Text('Advanced Settings'), actions: [
        if (devMode && device != null)
          IconButton(
              icon: const Icon(Icons.data_array),
              tooltip: 'Device log',
              onPressed: () => context.pushNamed(RouteNames.dataLog,
                  pathParameters: {'deviceId': deviceId})),
      ]),
      body: device == null
          ? const Center(child: Text('This device is no longer saved.'))
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: [
                  PowerModeSettingWidget(deviceId: deviceId),
                  if (defaultTargetPlatform == TargetPlatform.iOS)
                    _ChargingAlertsRow(deviceId: deviceId),
                  if (DeviceCapabilities.fromModel(
                          device.deviceModel ?? DeviceModel.unknown)
                      .supportsLocate())
                    ConnectedSettingLink(
                        deviceId: deviceId,
                        item: SettingItem(
                            title: 'Locate my Airspot',
                            assetIcon: Assets.findMyDevice,
                            route: RouteNames.findMyDevice)),
                  const _SectionTitle('Diagnostics'),
                  if (device.deviceModel == DeviceModel.airspotSlim)
                    SlimDiagnosticsExport(deviceId: deviceId),
                  FirmwareUpdateLogShare(deviceId: deviceId),
                  const _SectionTitle('Device actions'),
                  DisconnectDeviceWidget(device: device),
                  RestartDeviceAction(
                      sendRestart: () => ref
                          .read(
                              bleDeviceCommunicationProvider(deviceId).notifier)
                          .sendCommand(DeviceCmdUtils.restartDevice())),
                  PowerOffDeviceWidget(deviceId: deviceId),
                  const _SectionTitle('Data and reset'),
                  ForgetDeviceWidget(deviceId: deviceId),
                  EraseDeviceRecordWidget(deviceId: deviceId),
                  FactoryResetWidget(deviceId: deviceId),
                  if (devMode) DeviceDeveloperSettings(deviceId: deviceId),
                ]),
    );
  }
}

class _ChargingAlertsRow extends ConsumerWidget {
  const _ChargingAlertsRow({required this.deviceId});
  final String deviceId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = deviceSettingsProvider(deviceId);
    return SettingSwitchRow(
      title: 'Charging notifications',
      asset: Assets.alarmSettings,
      value: ref.watch(provider.select((s) => !s.chargingAlertsMuted)),
      onChanged: (enabled) {
        ref
            .read(provider.notifier)
            .updateSetting((s) => s.copyWith(chargingAlertsMuted: !enabled));
        if (!enabled) NotificationService.setChargingAlert(deviceId);
      },
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.title);
  final String title;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 16, bottom: 6),
        child: Semantics(
            header: true,
            child: Text(title, style: Theme.of(context).textTheme.titleSmall)),
      );
}
