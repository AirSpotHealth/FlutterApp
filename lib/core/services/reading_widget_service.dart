import 'package:airspothealth/core/models/device_settings.dart';
import 'package:airspothealth/core/models/live_activity_model.dart';
import 'package:airspothealth/core/services/widget_service.dart';
import 'package:airspothealth/core/services/zone_analysis_service.dart';

class ReadingWidgetService {
  Future<void> updateWidget({
    required String deviceId,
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

    // Calculate zone percentages for today (same as LiveActivityService)
    final zoneAnalysisService = ZoneAnalysisService();
    final zoneResult = await zoneAnalysisService.calculateZonePercentages(
      deviceId: deviceId,
      greenUpperLimit: deviceSettings?.thresholds.greenUpperLimit ?? 800,
      yellowUpperLimit: deviceSettings?.thresholds.yellowUpperLimit ?? 1000,
    );

    final model = LiveActivityModel(
      deviceId: deviceId,
      deviceName: deviceName,
      co2Value: displayCO2Value,
      powerMode: readingInterval,
      batteryLevel: int.parse(batteryLevel),
      isCharging: isCharging,
      isConnected: isConnected,
      alarmEnabled: deviceSettings?.alarmEnabled ?? false,
      vibrationEnabled: deviceSettings?.vibrationEnabled ?? false,
      co2History: displayCO2History,
      greenUpperLimit: deviceSettings?.thresholds.greenUpperLimit ?? 800,
      yellowUpperLimit: deviceSettings?.thresholds.yellowUpperLimit ?? 1000,
      graphMaxValue: deviceSettings?.graphMaxValue ?? 1600,
      graphMinValue: deviceSettings?.graphMinValue ?? 0,
      isRefreshing: false,
      greenZonePercentage: zoneResult.greenZonePercentage,
      yellowZonePercentage: zoneResult.yellowZonePercentage,
      redZonePercentage: zoneResult.redZonePercentage,
      dominantZone: zoneResult.dominantZone,
      dominantZonePercentage: zoneResult.dominantZonePercentage,
    );
    await WidgetService().updateWidgetData(deviceId: deviceId, data: model);
  }
}
