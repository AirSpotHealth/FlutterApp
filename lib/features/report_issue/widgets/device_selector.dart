import 'report_form_controls.dart';
import 'package:airspothealth/core/models/ble_device.dart';
import 'package:material_ui/material_ui.dart';

/// Dropdown selector for choosing a BLE device.
class DeviceSelector extends StatelessWidget {
  const DeviceSelector({
    super.key,
    required this.devices,
    required this.selectedDeviceId,
    required this.onChanged,
  });

  final List<BleDevice> devices;
  final String? selectedDeviceId;
  final ValueChanged<BleDevice?> onChanged;

  @override
  Widget build(BuildContext context) {
    return ReportDropdown<String>(
      hint: 'Select a device (optional)',
      value: devices.any((device) => device.deviceId == selectedDeviceId)
          ? selectedDeviceId
          : null,
      prefix: Padding(
          padding: const EdgeInsets.only(left: 12, right: 8),
          child: Icon(Icons.bluetooth_connected,
              color: Colors.blue.shade400, size: 20)),
      items: devices.map((device) {
        return DropdownMenuItem(
          value: device.deviceId,
          child: Text(device.alias ?? device.name),
        );
      }).toList(),
      onChanged: (deviceId) {
        final device = devices.where((d) => d.deviceId == deviceId).firstOrNull;
        onChanged(device);
      },
    );
  }
}
