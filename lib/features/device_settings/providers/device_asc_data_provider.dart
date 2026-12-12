import 'package:airspothealth/core/providers/ble_device_communication_provider.dart';
import 'package:airspothealth/core/utils/device_cmd_utils.dart';
import 'package:airspothealth/features/device_settings/models/asc_data.dart';
import 'package:airspothealth/features/device_settings/models/progress_model.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'device_asc_data_provider.g.dart';

@Riverpod(name: 'deviceASCDataProvider')
class DeviceASCDataNotifierNotifier extends _$DeviceASCDataNotifierNotifier {
  @override
  AsyncProgressValue<AscData> build(String arg) {
    request();
    return AsyncNone();
  }

  void request() {
    state = AsyncInProgress(0, message: "Requesting ASC data....");
    ref
        .read(bleDeviceCommunicationProvider(arg).notifier)
        .sendCommand(DeviceCmdUtils.getAscData());

    // after 5 seconds, reset the state
    Future.delayed(const Duration(seconds: 5), () {
      if (state is AsyncInProgress) {
        state = AsyncFailure("Failed to get ASC data: Timeout");
      }
    });
  }

  void setAscData(AscData data) {
    state = AsyncSuccess(data);
  }

  void cancelRequest() {
    if (state is AsyncInProgress) {
      state = AsyncNone();
    }
  }
}
