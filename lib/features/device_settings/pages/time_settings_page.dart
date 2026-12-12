import 'package:airspothealth/features/device_settings/widgets/device_setting_feedback.dart';
import 'package:airspothealth/core/providers/ble_device_communication_provider.dart';
import 'package:airspothealth/core/providers/device_settings_provider.dart';
import 'package:airspothealth/core/utils/device_cmd_utils.dart';
import 'package:airspothealth/features/device_settings/widgets/device_settings_scaffold.dart';
import 'package:airspothealth/features/device_settings/widgets/device_time_tile.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class TimeSettingsPage extends ConsumerStatefulWidget {
  const TimeSettingsPage({required this.deviceId, super.key});

  final String deviceId;

  @override
  ConsumerState<TimeSettingsPage> createState() => _TimeSettingsPageState();
}

class _TimeSettingsPageState extends ConsumerState<TimeSettingsPage> {
  late DateTime _manualTime;

  @override
  void initState() {
    super.initState();
    _manualTime = DateTime.now();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted &&
          ref.read(deviceSettingsProvider(widget.deviceId)).autoSyncTime) {
        _syncTime();
      }
    });
  }

  void _syncTime() {
    ref
        .read(bleDeviceCommunicationProvider(widget.deviceId).notifier)
        .sendCommand(DeviceCmdUtils.setTime());
  }

  void _updateAutoSync(bool value) {
    context.saveDeviceSetting(ref
        .read(deviceSettingsProvider(widget.deviceId).notifier)
        .setAutoSyncTime(value));
    if (!value) {
      _manualTime = DateTime.now();
    }
  }

  void _updateManualTime(DateTime time) {
    setState(() => _manualTime = time);
    ref
        .read(bleDeviceCommunicationProvider(widget.deviceId).notifier)
        .sendCommand(DeviceCmdUtils.setTime(
          hour: time.hour,
          min: time.minute,
        ));
  }

  @override
  Widget build(BuildContext context) {
    final autoSyncTime = ref.watch(
        deviceSettingsProvider(widget.deviceId).select((s) => s.autoSyncTime));
    return DeviceSettingsScaffold(
      deviceId: widget.deviceId,
      title: 'Time Settings',
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Sync with mobile device',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
            value: autoSyncTime,
            onChanged: _updateAutoSync,
          ),
          if (!autoSyncTime) ...[
            const Divider(),
            DeviceTimeTile(
                title: 'Manual Time',
                pickerTitle: 'Select time',
                time: _manualTime,
                padding: EdgeInsets.zero,
                leading: const Icon(Icons.access_time),
                onSelected: _updateManualTime),
          ],
        ],
      ),
    );
  }
}
