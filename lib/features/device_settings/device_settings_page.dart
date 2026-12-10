import 'widgets/firmware_update_log_share.dart';
import 'package:airspothealth/features/device_settings/widgets/initial_settling_notice.dart';
import 'models/slim_settling_state.dart';
import 'widgets/slim_measurement_icon.dart';
import 'package:airspothealth/features/device_settings/widgets/slim_settling_card.dart';
import 'package:airspothealth/core/services/history_coverage_service.dart';
import 'package:airspothealth/core/models/ble_device.dart';
import 'package:airspothealth/core/models/device_capabilities.dart';
import 'package:airspothealth/core/models/device_data.dart';
import 'package:airspothealth/core/models/device_model.dart';
import 'package:airspothealth/core/models/device_settings.dart';
import 'package:airspothealth/core/providers/ble_device_communication_provider.dart';
import 'package:airspothealth/core/providers/ble_saved_devices_provider.dart';
import 'package:airspothealth/core/providers/device_settings_provider.dart';
import 'package:airspothealth/core/providers/isar_service_provider.dart';
import 'package:airspothealth/core/router/route_names.dart';
import 'package:airspothealth/core/services/live_activity_service.dart';
import 'package:airspothealth/core/utils/assets.dart';
import 'package:airspothealth/core/utils/constants.dart';
import 'package:airspothealth/core/utils/device_cmd_utils.dart';
import 'package:airspothealth/core/utils/extensions.dart';
import 'package:airspothealth/core/widgets/icon_bg_widget.dart';
import 'package:airspothealth/features/add_device/providers/ble_device_connection_provider.dart';
import 'package:airspothealth/features/app_setup/providers/dev_mode_provider.dart';
import 'package:airspothealth/features/device_graph/providers/ble_device_provider.dart';
import 'package:airspothealth/features/device_graph/providers/device_history_data_request_provider.dart';
import 'package:airspothealth/features/device_settings/models/setting_item.dart';
import 'package:airspothealth/features/device_settings/widgets/alarm_setting_widget.dart';
import 'package:airspothealth/features/device_settings/widgets/auto_connect_setting_widget.dart';
import 'package:airspothealth/features/device_settings/widgets/cloud_sync_setting_widget.dart';
import 'package:airspothealth/features/device_settings/widgets/device_data_dump_widget.dart';
import 'package:airspothealth/features/device_settings/widgets/device_settings_name_widget.dart';
import 'package:airspothealth/features/device_settings/widgets/device_variant_widget.dart';
import 'package:airspothealth/features/device_settings/widgets/disconnect_device_widget.dart';
import 'package:airspothealth/features/device_settings/widgets/erase_device_record_widget.dart';
import 'package:airspothealth/features/device_settings/widgets/factory_reset_widget.dart';
import 'package:airspothealth/features/device_settings/widgets/flight_mode_widget.dart';
import 'package:airspothealth/features/device_settings/widgets/forget_device_widget.dart';
import 'package:airspothealth/features/device_settings/widgets/live_activity_setting_widget.dart';
import 'package:airspothealth/features/device_settings/widgets/populate_fake_data_widget.dart';
import 'package:airspothealth/features/device_settings/widgets/power_off_device_widget.dart';
import 'package:airspothealth/features/device_settings/widgets/restart_device_action.dart';
import 'package:airspothealth/features/device_settings/widgets/sensor_error_widget.dart';
import 'package:airspothealth/features/device_settings/widgets/setting_item_widget.dart';
import 'package:airspothealth/features/device_settings/widgets/slim_diagnostics_export.dart';
import 'package:airspothealth/features/device_settings/widgets/vibrate_setting_widget.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:isar_plus/isar_plus.dart';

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
      final from = GoRouterState.of(context).uri.queryParameters['from'];
      if (from == 'expired') {
        // Remove only this device's Live Activity (not all devices)
        LiveActivityService()
            .removeDeviceLiveActivity(widget.deviceId)
            .ignore();
        // toggle live activity setting to false
        ref
            .read(deviceSettingsProvider(widget.deviceId).notifier)
            .updateSettings(ref
                .read(deviceSettingsProvider(widget.deviceId))
                .copyWith(showLiveActivity: false));

        ref.invalidate(deviceSettingsProvider(widget.deviceId));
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
    final BleDevice? device = ref.read(bleDeviceProvider(widget.deviceId));

    final bool devMode = ref.watch(devModeProvider);

    if (device == null) {
      ref.context.showSnackBar(
          'This device is no longer saved. Add it again to open its settings.');
      context.pop();
      return const SizedBox();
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
            AlarmSettingWidget(deviceId: widget.deviceId),
          if (capabilities.hasVibration())
            VibrateSettingWidget(deviceId: widget.deviceId),
          AutoConnectSettingWidget(deviceId: widget.deviceId),
          LiveActivitySettingWidget(deviceId: widget.deviceId),
          if (capabilities.supportsTimeSettings()) _buildTimeSettingWidget(ref),
          PowerModeSettingWidget(deviceId: widget.deviceId),
          ..._buildSettingsList(ref, capabilities),
          if (capabilities.supportsManualFlightMode())
            FlightModeWidget(deviceId: widget.deviceId),
          // DeviceDataDownloadSettingWidget(deviceId: deviceId),
          DisconnectDeviceWidget(device: device),
          ForgetDeviceWidget(deviceId: widget.deviceId),
          RestartDeviceWidget(deviceId: widget.deviceId),
          PowerOffDeviceWidget(deviceId: widget.deviceId),
          EraseDeviceRecordWidget(deviceId: widget.deviceId),
          FactoryResetWidget(deviceId: widget.deviceId),
          if (device.deviceModel == DeviceModel.airspotSlim)
            SlimDiagnosticsExport(deviceId: widget.deviceId),
          FirmwareUpdateLogShare(deviceId: widget.deviceId),
          if (devMode) ..._addDevModeWidgets(ref),
        ],
      ),
    );
  }

  List<Widget> _addDevModeWidgets(WidgetRef ref) {
    return [
      const SizedBox(height: 16),
      Text(
        'Dev Settings',
        style: TextStyle(
          color: Colors.black,
          fontSize: 14,
          fontWeight: FontWeight.bold,
        ),
      ),
      const SizedBox(height: 8),
      SettingItemWidget(
        item: SettingItem(
          title: 'Sensor Configuration',
          assetIcon: Assets.recalibrateSettings,
          route: RouteNames.sensorConfiguration,
        ),
        onTap: () {
          ref.context.pushNamed(RouteNames.sensorConfiguration,
              pathParameters: {'deviceId': widget.deviceId});
        },
      ),
      SensorErrorWidget(deviceId: widget.deviceId),
      PopulateFakeDataWidget(deviceId: widget.deviceId),
      TurnOffBluetoothWidget(deviceId: widget.deviceId),
      DeleteLocalCacheWidget(deviceId: widget.deviceId),
      DeviceDataDumpWidget(deviceId: widget.deviceId),
      // ImportCsvDataWidget(deviceId: deviceId),
      SetAscDurationWidget(deviceId: widget.deviceId),
      DeviceVariantWidget(deviceId: widget.deviceId),
    ];
  }

  SettingItemWidget _buildTimeSettingWidget(WidgetRef ref) {
    return SettingItemWidget(
      item: SettingItem(
        title: 'Time Settings',
        assetIcon: Assets.timeSettings,
        route: RouteNames.timeSettings,
      ),
      onTap: () {
        if (!ref
            .read(bleDeviceConnectionProvider(widget.deviceId).notifier)
            .isConnected) {
          ref.context.showSnackBar('Device not connected');

          Navigator.of(ref.context).pop();
          return;
        }

        ref.context.pushNamed(RouteNames.timeSettings,
            pathParameters: {'deviceId': widget.deviceId});
      },
    );
  }

  Iterable<Widget> _buildSettingsList(
      WidgetRef ref, DeviceCapabilities capabilities) {
    return _capabilitySettingsItems(capabilities).map(
      (item) => SettingItemWidget(
        item: item,
        onTap: () {
          if (!ref
              .read(bleDeviceConnectionProvider(widget.deviceId).notifier)
              .isConnected) {
            ref.context.showSnackBar('Device not connected');

            Navigator.of(ref.context).pop();
            return;
          }

          if (item.suffixWidget != null) return;

          if (item.route != null) {
            ref.context.pushNamed(item.route!,
                pathParameters: {'deviceId': widget.deviceId});
          }
        },
      ),
    );
  }
}

class PowerModeSettingWidget extends ConsumerWidget {
  const PowerModeSettingWidget({
    super.key,
    required this.deviceId,
  });

  final String deviceId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final PowerMode powerMode =
        ref.watch(deviceSettingsProvider(deviceId)).powerMode;

    final device = ref.watch(bleDeviceProvider(deviceId));
    final nativeModes = device.deviceModel == DeviceModel.airspotSlim;
    return SettingItemWidget(
      item: SettingItem(
        title: nativeModes
            ? '${Constants.co2Text} measurement mode'
            : '${Constants.co2Text} reading rate',
        assetIcon: nativeModes ? null : powerMode.assetIcon,
        leadingWidget: nativeModes
            ? SlimMeasurementIcon(
                mode: SlimSettlingState.nativeTestModesSupported(
                        device.firmwareVersion)
                    ? powerMode
                    : null)
            : null,
        route: RouteNames.powerModeSettings,
      ),
      onTap: () {
        if (!ref
            .read(bleDeviceConnectionProvider(deviceId).notifier)
            .isConnected) {
          ref.context.showSnackBar('Device not connected');

          Navigator.of(ref.context).pop();
          return;
        }

        ref.context.pushNamed(RouteNames.powerModeSettings,
            pathParameters: {'deviceId': deviceId});
      },
    );
  }
}

class TurnOffBluetoothWidget extends ConsumerWidget {
  const TurnOffBluetoothWidget({required this.deviceId, super.key});

  final String deviceId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SettingItemWidget(
      item: SettingItem(
        title: 'Turn off Device BT',
        assetIcon: Assets.autoConnectSettings,
        suffixWidget: const SizedBox(),
        leadingWidget: IconBgWidget(
            backgroundColor: Colors.deepPurpleAccent,
            child: Icon(Icons.bluetooth_disabled, color: Colors.black)),
      ),
      onTap: () {
        ref
            .read(bleDeviceCommunicationProvider(deviceId).notifier)
            .sendCommand(DeviceCmdUtils.turnOffBluetooth());
      },
    );
  }
}

class DeleteLocalCacheWidget extends ConsumerWidget {
  const DeleteLocalCacheWidget({required this.deviceId, super.key});

  final String deviceId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SettingItemWidget(
      item: SettingItem(
        title: 'Delete Local Cache',
        assetIcon: Assets.autoConnectSettings,
        suffixWidget: const SizedBox(),
        leadingWidget: IconBgWidget(
            backgroundColor: Colors.deepOrange,
            child: Icon(Icons.delete, color: Colors.black)),
      ),
      onTap: () {
        ref.read(isarServiceProvider).write((isar) {
          isar.deviceDatas.where().deviceIdEqualTo(deviceId).deleteAll();
          HistoryCoverageService.clearDevice(isar, deviceId);
        });
        // remove last fetched date from the cache
        ref
            .read(bleSavedDevicesProvider.notifier)
            .resetDeviceFetchTime(deviceId);

        ref.invalidate(deviceHistoryDataRequestProvider(deviceId));

        ref.context.showSnackBar('Local cache deleted');
      },
    );
  }
}

class RestartDeviceWidget extends ConsumerWidget {
  const RestartDeviceWidget({required this.deviceId, super.key});

  final String deviceId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return RestartDeviceAction(
      sendRestart: () => ref
          .read(bleDeviceCommunicationProvider(deviceId).notifier)
          .sendCommand(DeviceCmdUtils.restartDevice()),
    );
  }
}

class SetAscDurationWidget extends ConsumerWidget {
  const SetAscDurationWidget({required this.deviceId, super.key});

  final String deviceId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Row(children: [
      IconBgWidget(
        backgroundColor: Colors.deepPurpleAccent,
        child: Icon(Icons.timer_outlined, color: Colors.black),
      ),
      const SizedBox(width: 16),
      Expanded(
        child: TextFormField(
          onTapOutside: (value) {
            FocusScope.of(context).unfocus();
          },
          decoration: InputDecoration(
            isDense: true,
            labelText: 'ASC Duration (seconds)',
          ),
          validator: (value) {
            if (value == null || value.isEmpty) return 'Duration is required';

            final int? duration = int.tryParse(value);

            if (duration == null) return 'Invalid duration';

            if (duration < 30) return 'Duration must be at least 30 seconds';

            return null;
          },
          onFieldSubmitted: (value) => _onDurationSubmitted(value, ref),
        ),
      ),
    ]);
  }

  void _onDurationSubmitted(String value, WidgetRef ref) {
    if (value.isEmpty) return;

    final int? duration = int.tryParse(value);

    if (duration == null) return;

    if (duration < 30) return;

    ref
        .read(bleDeviceCommunicationProvider(deviceId).notifier)
        .sendCommand(DeviceCmdUtils.setAscDuration(duration));
  }
}
