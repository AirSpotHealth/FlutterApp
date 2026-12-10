import 'package:airspothealth/features/device_settings/widgets/firmware_update_log_share.dart';
import 'package:airspothealth/features/device_settings/widgets/initial_settling_notice.dart';
import 'package:airspothealth/features/device_settings/widgets/slim_settling_card.dart';
import 'package:airspothealth/core/models/ble_device.dart';
import 'package:airspothealth/core/models/device_capabilities.dart';
import 'package:airspothealth/core/models/device_model.dart';
import 'package:airspothealth/core/providers/ble_device_communication_provider.dart';
import 'package:airspothealth/core/providers/device_settings_provider.dart';
import 'package:airspothealth/core/router/route_names.dart';
import 'package:airspothealth/core/services/live_activity_service.dart';
import 'package:airspothealth/core/utils/assets.dart';
import 'package:airspothealth/core/utils/device_cmd_utils.dart';
import 'package:airspothealth/features/app_setup/providers/dev_mode_provider.dart';
import 'package:airspothealth/features/device_graph/providers/ble_device_provider.dart';
import 'package:airspothealth/features/device_settings/models/setting_item.dart';
import 'package:airspothealth/features/device_settings/widgets/alarm_setting_widget.dart';
import 'package:airspothealth/features/device_settings/widgets/auto_connect_setting_widget.dart';
import 'package:airspothealth/features/device_settings/widgets/cloud_sync_setting_widget.dart';
import 'package:airspothealth/features/device_settings/widgets/device_settings_name_widget.dart';
import 'package:airspothealth/features/device_settings/widgets/disconnect_device_widget.dart';
import 'package:airspothealth/features/device_settings/widgets/erase_device_record_widget.dart';
import 'package:airspothealth/features/device_settings/widgets/factory_reset_widget.dart';
import 'package:airspothealth/features/device_settings/widgets/flight_mode_widget.dart';
import 'package:airspothealth/features/device_settings/widgets/forget_device_widget.dart';
import 'package:airspothealth/features/device_settings/widgets/live_activity_setting_widget.dart';
import 'package:airspothealth/features/device_settings/widgets/power_off_device_widget.dart';
import 'package:airspothealth/features/device_settings/widgets/restart_device_action.dart';
import 'package:airspothealth/features/device_settings/widgets/slim_diagnostics_export.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'widgets/connected_setting_link.dart';
import 'widgets/device_developer_settings.dart';
import 'widgets/power_mode_setting_widget.dart';

class DeviceSettingsPage extends ConsumerStatefulWidget {
  const DeviceSettingsPage({required this.deviceId, super.key});

  final String deviceId;

  @override
  ConsumerState<DeviceSettingsPage> createState() => _DeviceSettingsPageState();
}

class _DeviceSettingsPageState extends ConsumerState<DeviceSettingsPage> {
  @override
  void initState() {
    super.initState();
    // Invalidate settings on first frame if opened from expired link
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final from = GoRouterState.of(context).uri.queryParameters['from'];
      if (from == 'expired' &&
          ref.read(savedDeviceProvider(widget.deviceId)) != null) {
        // Remove only this device's Live Activity (not all devices)
        LiveActivityService()
            .removeDeviceLiveActivity(widget.deviceId)
            .ignore();
        // toggle live activity setting to false
        ref
            .read(deviceSettingsProvider(widget.deviceId).notifier)
            .updateSetting((s) => s.copyWith(showLiveActivity: false));
      }
    });
  }

  List<SettingItem> _capabilitySettingsItems(DeviceCapabilities caps) {
    return [
      if (caps.supportsScreenSettings())
        SettingItem(
          title: 'Device Screen Settings',
          assetIcon: Assets.screenSettings,
          route: RouteNames.screenSettings,
        ),
      // Directly under CO₂ reading rate — people need this when the button and LED are the display.
      if (caps.supportsSlimLedStatus())
        SettingItem(
          title: 'Button, LED and Charging Guide',
          assetIcon: Assets.screenSettings,
          route: RouteNames.slimStatusLed,
        ),
      if (caps.supportsNotificationSettings())
        SettingItem(
          title: 'Notification Settings',
          assetIcon: Assets.alarmSettings,
          route: RouteNames.notificationSettings,
        ),
      if (caps.supportsSlimLedStatus())
        SettingItem(
          title: 'CO₂ Zone Settings',
          assetIcon: Assets.screenSettings,
          route: RouteNames.slimLedSettings,
        ),
      if (caps.supportsDnd())
        SettingItem(
          title: 'Do Not Disturb',
          assetIcon: Assets.doNotDisturbSettings,
          route: RouteNames.doNotDisturbSettings,
        ),
      if (caps.supportsDeviceUpdate())
        SettingItem(
          title: 'AirSpot Device Update',
          assetIcon: Assets.deviceUpdate,
          route: RouteNames.deviceUpdate,
        ),
      if (caps.supportsCalibration())
        SettingItem(
          title: caps.supportsSlimLedStatus()
              ? 'CO₂ Calibration'
              : 'Calibrate Device',
          assetIcon: Assets.recalibrateSettings,
          route: RouteNames.recalibrateSettings,
        ),
      if (caps.supportsLocate())
        SettingItem(
          title: 'Locate my Airspot',
          assetIcon: Assets.findMyDevice,
          route: RouteNames.findMyDevice,
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final BleDevice? device = ref.watch(savedDeviceProvider(widget.deviceId));

    final bool devMode = ref.watch(devModeProvider);

    if (device == null) {
      return Scaffold(
          appBar: AppBar(title: const Text('Settings')),
          body: const Center(
              child: Text(
                  'This device is no longer saved. Add it again to open its settings.')));
    }

    final capabilities = DeviceCapabilities.fromModel(
      device.deviceModel ?? DeviceModel.unknown,
    );

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: DeviceSettingsNameWidget(deviceId: widget.deviceId),
        actions: [
          if (devMode)
            IconButton(
              icon: Icon(Icons.data_array),
              onPressed: () {
                context.pushNamed(RouteNames.dataLog,
                    pathParameters: {'deviceId': widget.deviceId});
              },
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.only(left: 16, right: 16, bottom: 16),
        children: [
          InitialSettlingNotice(deviceId: widget.deviceId),
          SlimSettlingCard(deviceId: widget.deviceId, showInactive: false),
          CloudSyncSettingWidget(deviceId: widget.deviceId),
          if (capabilities.hasAlarm())
            AlarmSettingWidget(
                deviceId: widget.deviceId, output: AlarmOutput.sound),
          if (capabilities.hasVibration())
            AlarmSettingWidget(
                deviceId: widget.deviceId, output: AlarmOutput.vibration),
          AutoConnectSettingWidget(deviceId: widget.deviceId),
          LiveActivitySettingWidget(deviceId: widget.deviceId),
          if (capabilities.supportsTimeSettings())
            ConnectedSettingLink(
                deviceId: widget.deviceId,
                item: SettingItem(
                  title: 'Time Settings',
                  assetIcon: Assets.timeSettings,
                  route: RouteNames.timeSettings,
                )),
          PowerModeSettingWidget(deviceId: widget.deviceId),
          for (final item in _capabilitySettingsItems(capabilities))
            ConnectedSettingLink(deviceId: widget.deviceId, item: item),
          if (capabilities.supportsManualFlightMode())
            FlightModeWidget(deviceId: widget.deviceId),
          DisconnectDeviceWidget(device: device),
          ForgetDeviceWidget(deviceId: widget.deviceId),
          RestartDeviceAction(
              sendRestart: () => ref
                  .read(
                      bleDeviceCommunicationProvider(widget.deviceId).notifier)
                  .sendCommand(DeviceCmdUtils.restartDevice())),
          PowerOffDeviceWidget(deviceId: widget.deviceId),
          EraseDeviceRecordWidget(deviceId: widget.deviceId),
          FactoryResetWidget(deviceId: widget.deviceId),
          if (device.deviceModel == DeviceModel.airspotSlim)
            SlimDiagnosticsExport(deviceId: widget.deviceId),
          FirmwareUpdateLogShare(deviceId: widget.deviceId),
          if (devMode) DeviceDeveloperSettings(deviceId: widget.deviceId),
        ],
      ),
    );
  }
}
