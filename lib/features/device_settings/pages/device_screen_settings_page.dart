import 'package:airspothealth/features/device_settings/widgets/device_setting_feedback.dart';
import 'package:airspothealth/core/providers/device_settings_provider.dart';
import 'package:airspothealth/core/utils/extensions.dart';
import 'package:airspothealth/features/device_settings/widgets/co2_ppm_range_picker_widget.dart';
import 'package:airspothealth/features/device_settings/widgets/device_settings_name_widget.dart';
import 'package:airspothealth/features/device_settings/widgets/device_ui_mode_widget.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class DeviceScreenSettingsPage extends ConsumerWidget {
  const DeviceScreenSettingsPage({required this.deviceId, super.key});

  final String deviceId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = deviceSettingsProvider(deviceId);
    final continuous =
        ref.watch(settings.select((s) => s.continuosScreenEnabled));

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
          title: DeviceSettingsNameWidget(
        deviceId: deviceId,
        suffixText: 'Screen Settings',
      )),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          DeviceUIModeWidget(deviceId: deviceId),
          const SizedBox(height: 8),
          const Divider(),
          const SizedBox(height: 8),
          Co2PpmRangePickerWidget(deviceId: deviceId),
          const SizedBox(height: 8),
          const Divider(),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Screen on Continuously',
                  style: context.textTheme.bodyMedium?.weight600,
                ),
              ),
              Switch(
                  value: continuous,
                  onChanged: (value) => context.saveDeviceSetting(
                      ref.read(settings.notifier).setContinuousScreen(value))),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'To maintain battery power the screen is on for 10 seconds in low and medium power modes and 1 minute in high power mode.',
            style: context.textTheme.bodySmall?.weight500?.copyWith(
              color: context.textTheme.bodySmall?.color?.withValues(alpha: .7),
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}
