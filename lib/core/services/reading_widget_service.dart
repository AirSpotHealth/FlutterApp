import 'package:airspothealth/core/models/device_settings.dart';
import 'package:airspothealth/core/models/live_activity_model.dart';
import 'package:airspothealth/core/services/widget_service.dart';
import 'package:airspothealth/core/services/device_repository.dart';

class ReadingWidgetService {
  ReadingWidgetService(this.repository);
  final DeviceRepository repository;

  Future<void> updateWidget({
    required String deviceName,
    required int co2Value,
    required DeviceSettings? deviceSettings,
    required String readingInterval,
    required String batteryLevel,
    required bool isCharging,
    required bool isConnected,
    required List<int> co2History,
  }) async {
    final displayCO2Value = co2Value < 400 ? 400 : co2Value;
    final displayCO2History =
        co2History.map((value) => value < 400 ? 400 : value).toList();

    final thresholds = deviceSettings?.thresholds ?? const DeviceThresholds();
    final zoneResult = await repository.widgetZones(DateTime.now(), thresholds);

    final model = LiveActivityModel(
      deviceId: repository.deviceId,
      deviceName: deviceName,
      co2Value: displayCO2Value,
      powerMode: readingInterval,
      batteryLevel: int.parse(batteryLevel),
      isCharging: isCharging,
      isConnected: isConnected,
      alarmEnabled: deviceSettings?.alarmEnabled ?? false,
      vibrationEnabled: deviceSettings?.vibrationEnabled ?? false,
      co2History: displayCO2History,
      greenUpperLimit: thresholds.greenUpperLimit,
      yellowUpperLimit: thresholds.yellowUpperLimit,
      graphMaxValue: deviceSettings?.graphMaxValue ?? 1600,
      graphMinValue: deviceSettings?.graphMinValue ?? 0,
      isRefreshing: false,
      greenZonePercentage: zoneResult.greenPercentage,
      yellowZonePercentage: zoneResult.yellowPercentage,
      redZonePercentage: zoneResult.redPercentage,
      dominantZone: zoneResult.dominantZone,
      dominantZonePercentage: zoneResult.dominantZonePercentage,
    );
    await WidgetService()
        .updateWidgetData(deviceId: repository.deviceId, data: model);
  }
}
