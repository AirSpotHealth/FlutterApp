import 'package:airspothealth/features/device_settings/widgets/device_settings_name_widget.dart';
import 'package:material_ui/material_ui.dart';

/// The shared device name and page layout for settings subpages.
class DeviceSettingsScaffold extends StatelessWidget {
  const DeviceSettingsScaffold({
    required this.deviceId,
    required this.title,
    required this.body,
    super.key,
  });

  final String deviceId;
  final String title;
  final Widget body;

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
            title: DeviceSettingsNameWidget(
                deviceId: deviceId, suffixText: title)),
        body: body,
      );
}
