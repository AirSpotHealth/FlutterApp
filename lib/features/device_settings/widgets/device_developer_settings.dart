import 'package:airspothealth/core/models/device_model.dart';
import 'package:airspothealth/core/providers/ble_device_communication_provider.dart';
import 'package:airspothealth/core/providers/ble_saved_devices_provider.dart';
import 'package:airspothealth/core/router/route_names.dart';
import 'package:airspothealth/core/utils/assets.dart';
import 'package:airspothealth/core/utils/device_cmd_utils.dart';
import 'package:airspothealth/core/utils/extensions.dart';
import 'package:airspothealth/core/widgets/icon_bg_widget.dart';
import 'package:airspothealth/features/device_settings/models/setting_item.dart';
import 'package:airspothealth/features/device_settings/widgets/device_data_dump_widget.dart';
import 'package:airspothealth/features/device_settings/widgets/device_variant_widget.dart';
import 'package:airspothealth/features/device_settings/widgets/populate_fake_data_widget.dart';
import 'package:airspothealth/features/device_settings/widgets/sensor_error_widget.dart';
import 'package:airspothealth/features/device_settings/widgets/setting_item_widget.dart';
import 'package:airspothealth/features/device_settings/widgets/firmware_update_log_share.dart';
import 'package:airspothealth/features/device_settings/widgets/slim_diagnostics_export.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class DeviceDeveloperSettings extends StatelessWidget {
  const DeviceDeveloperSettings(
      {required this.deviceId, required this.model, super.key});
  final String deviceId;
  final DeviceModel? model;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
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
          if (model == DeviceModel.airspotSlim)
            SlimDiagnosticsExport(deviceId: deviceId),
          FirmwareUpdateLogShare(deviceId: deviceId),
          SettingItemWidget(
            item: SettingItem(
              title: 'Sensor Configuration',
              assetIcon: Assets.recalibrateSettings,
              route: RouteNames.sensorConfiguration,
            ),
            onTap: () {
              context.pushNamed(RouteNames.sensorConfiguration,
                  pathParameters: {'deviceId': deviceId});
            },
          ),
          SensorErrorWidget(deviceId: deviceId),
          PopulateFakeDataWidget(deviceId: deviceId),
          _TurnOffBluetoothWidget(deviceId: deviceId),
          _DeleteLocalCacheWidget(deviceId: deviceId),
          DeviceDataDumpWidget(deviceId: deviceId),
          _SetAscDurationWidget(deviceId: deviceId),
          DeviceVariantWidget(deviceId: deviceId),
        ],
      );
}

class _TurnOffBluetoothWidget extends ConsumerWidget {
  const _TurnOffBluetoothWidget({required this.deviceId});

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

class _DeleteLocalCacheWidget extends ConsumerWidget {
  const _DeleteLocalCacheWidget({required this.deviceId});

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
        ref
            .read(bleSavedDevicesProvider.notifier)
            .resetDeviceFetchTime(deviceId, clearReadings: true);
        ref.context.showSnackBar('Local cache deleted');
      },
    );
  }
}

class _SetAscDurationWidget extends ConsumerWidget {
  const _SetAscDurationWidget({required this.deviceId});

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
