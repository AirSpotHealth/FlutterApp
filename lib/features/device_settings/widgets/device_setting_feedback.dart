import 'package:airspothealth/core/providers/device_settings_provider.dart';
import 'package:airspothealth/core/utils/extensions.dart';
import 'package:material_ui/material_ui.dart';

extension DeviceSettingFeedback on BuildContext {
  Future<bool> saveDeviceSetting(Future<void> write, {String? success}) async {
    try {
      await write;
      if (mounted && success != null) showSnackBar(success);
      return true;
    } on DeviceSettingBusy {
      if (mounted) {
        showSnackBar('Another setting is being saved. Please try again.');
      }
    } catch (_) {
      if (mounted) {
        showSnackBar(
            'Could not save the device setting. Reconnect and try again.');
      }
    }
    return false;
  }
}
