import 'package:airspothealth/core/providers/device_settings_provider.dart';
import 'package:airspothealth/features/device_settings/widgets/device_setting_feedback.dart';
import 'package:airspothealth/features/device_settings/widgets/device_settings_scaffold.dart';
import 'package:airspothealth/features/device_settings/widgets/device_time_tile.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class DndSettingsPage extends ConsumerWidget {
  const DndSettingsPage({required this.deviceId, super.key});

  final String deviceId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = deviceSettingsProvider(deviceId);
    final (enabled, start, end) = ref.watch(
        provider.select((s) => (s.dndEnabled, s.dndStartTime, s.dndEndTime)));
    final settings = ref.read(provider.notifier);

    return DeviceSettingsScaffold(
      deviceId: deviceId,
      title: 'Do not disturb Settings',
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(children: [
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16),
            title: const Text('Do not disturb',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
            trailing: Switch(
                value: enabled,
                onChanged: (value) =>
                    context.saveDeviceSetting(settings.setDnd(enabled: value))),
          ),
          if (enabled) ...[
            DeviceTimeTile(
                title: 'Start time',
                pickerTitle: 'Select start time',
                time: start,
                defaultHour: 22,
                onSelected: (value) =>
                    context.saveDeviceSetting(settings.setDnd(start: value))),
            DeviceTimeTile(
                title: 'End time',
                pickerTitle: 'Select end time',
                time: end,
                defaultHour: 6,
                onSelected: (value) =>
                    context.saveDeviceSetting(settings.setDnd(end: value))),
          ],
        ]),
      ),
    );
  }
}
