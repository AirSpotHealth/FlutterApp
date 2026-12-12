/// Route names for the application
/// This class is used to define the route names for the application.
class RouteNames {
  // Home route
  static const String home = '/';

  // Devices route
  static const String devices = '/devices';

  // Add device route
  static const String addDevice = 'add-device';

  /// device details route
  static const String deviceDetails = '/device-details';

  // Device settings route
  static const String advancedDeviceSettings = '/advanced-device-settings';
  static const String deviceSettings = '/device-settings';

  // Device data route
  static const String deviceGraph = '/device-graph';

  /// airgraph route
  static const String airgraph = '/airgraph';

  /// app setup route
  static const String appSetup = '/app-setup';

  /// solutions route
  static const String solutions = '/solutions';

  /// find my device route
  static const String findMyDevice = '/find-my-device';

  /// latest news route
  static const String latestNews = '/latest-news';

  /// app updates route
  static const String appUpdates = '/app-updates';

  /// privacy policy route
  static const String privacyPolicy = '/privacy-policy';

  /// time settings route
  static const String timeSettings = '/time-settings';

  /// power mode settings route
  static const String powerModeSettings = '/power-mode-settings';

  /// ppm settings route
  static const String ppmSettings = '/ppm-settings';

  /// screen settings route
  static const String screenSettings = '/screen-settings';

  /// Slim CO₂ LED threshold settings
  static const String slimLedSettings = '/slim-led-settings';

  /// Slim LED and charging guide (no e-ink screen)
  static const String slimStatusLed = '/slim-status-led';

  /// recalibrate settings route
  static const String recalibrateSettings = '/recalibrate-settings';

  /// device update route
  static const String deviceUpdate = '/device-update';

  /// data log route
  static const String dataLog = '/data-log';

  /// do not disturb settings route
  static const String doNotDisturbSettings = '/do-not-disturb-settings';

  /// advanced alarm settings route
  static const String advancedAlarmSettings = '/advanced-alarm-settings';

  /// notification settings route
  static const String notificationSettings = '/notification-settings';

  /// advanced notification settings (thresholds, timing, quiet hours)
  static const String notificationAdvancedSettings =
      '/notification-advanced-settings';

  /// notification history (ventilation events)
  static const String notificationHistory = '/notification-history';

  /// single ventilation event detail
  static const String ventilationEventDetail = '/ventilation-event-detail';

  /// sensor configuration route
  static const String sensorConfiguration = '/sensor-configuration';

  /// factory test route
  static const String factoryTest = '/factory-test';

  /// map handoff route (deep link handler)
  static const String mapHandoff = '/map-handoff';

  /// report issue route
  static const String reportIssue = '/report-issue';
}
