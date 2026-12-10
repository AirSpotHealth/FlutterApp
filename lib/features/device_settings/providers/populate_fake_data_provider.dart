import 'package:airspothealth/core/providers/ble_device_communication_provider.dart';
import 'package:airspothealth/core/utils/device_cmd_utils.dart';
import 'package:airspothealth/features/device_settings/models/progress_model.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'populate_fake_data_provider.g.dart';

@Riverpod(name: 'populateFakeDataProvider', keepAlive: true)
class PopulateFakeDataNotifier extends _$PopulateFakeDataNotifier {
  @override
  AsyncProgressValue<void> build(String arg) {
    return AsyncNone();
  }

  void populateFakeData() {
    state = AsyncInProgress(0.0, message: "Populating fake data...");

    ref
        .read(bleDeviceCommunicationProvider(arg).notifier)
        .sendCommand(DeviceCmdUtils.populateFakeData());
  }

  void populateFakeDataComplete() {
    state = AsyncSuccess(null);
  }
}
