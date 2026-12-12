import 'package:airspothealth/features/device_settings/pages/advanced_device_settings_page.dart';
import 'package:airspothealth/core/router/redirect_handler.dart';
import 'package:airspothealth/core/router/route_names.dart';
import 'package:airspothealth/features/add_device/add_device_page.dart';
import 'package:airspothealth/features/advanced_alarm_settings/advanced_alarm_settings_page.dart';
import 'package:airspothealth/features/app_setup/app_setup_page.dart';
import 'package:airspothealth/features/app_setup/app_updates_page.dart';
import 'package:airspothealth/features/app_setup/latest_news_page.dart';
import 'package:airspothealth/features/app_setup/privacy_policy_page.dart';
import 'package:airspothealth/features/device_graph/device_graph_page.dart';
import 'package:airspothealth/features/device_settings/device_settings_page.dart';
import 'package:airspothealth/features/device_settings/pages/device_log_page.dart';
import 'package:airspothealth/features/device_settings/pages/device_screen_settings_page.dart';
import 'package:airspothealth/features/device_settings/pages/device_update_page.dart';
import 'package:airspothealth/features/device_settings/pages/dnd_settings_page.dart';
import 'package:airspothealth/features/device_settings/pages/power_mode_settings_page.dart';
import 'package:airspothealth/features/device_settings/pages/recalibrate_device_page.dart';
import 'package:airspothealth/features/device_settings/pages/slim_status_page.dart';
import 'package:airspothealth/features/device_settings/pages/slim_led_settings_page.dart';
import 'package:airspothealth/features/device_settings/pages/time_settings_page.dart';
import 'package:airspothealth/features/device_settings/widgets/sensor_configuration_page.dart';
import 'package:airspothealth/features/devices/devices_page.dart';
import 'package:airspothealth/features/factory_test/factory_test_wrapper.dart';
import 'package:airspothealth/features/find_my_device/find_my_device_page.dart';
import 'package:airspothealth/features/home/homepage.dart';
import 'package:airspothealth/features/notification_settings/notification_advanced_settings_page.dart';
import 'package:airspothealth/features/notification_settings/notification_history_page.dart';
import 'package:airspothealth/features/notification_settings/notification_settings_page.dart';
import 'package:airspothealth/features/notification_settings/ventilation_event_detail_page.dart';
import 'package:airspothealth/features/report_issue/report_issue_page.dart';
import 'package:airspothealth/features/solutions/solutions_page.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:airspothealth/features/app_setup/providers/dev_mode_provider.dart';
import 'package:go_router/go_router.dart';

class AppRouter {
  static final navigatorKey = GlobalKey<NavigatorState>();

  static String? _requireDeveloperMode(
      BuildContext context, GoRouterState state) {
    if (ProviderScope.containerOf(context, listen: false)
        .read(devModeProvider)) {
      return null;
    }
    final deviceId = state.pathParameters['deviceId'];
    return deviceId == null
        ? RouteNames.home
        : state.namedLocation(RouteNames.deviceDetails,
            pathParameters: {'deviceId': deviceId});
  }

  static final router = GoRouter(
    navigatorKey: navigatorKey,
    initialLocation: RouteNames.home,
    debugLogDiagnostics: true,
    redirect: RedirectHandler.handleRedirect,
    routes: [
      // Map handoff internal route (optional: for manual triggering)
      GoRoute(
        path: RouteNames.mapHandoff,
        name: RouteNames.mapHandoff,
        builder: (context, state) {
          // This route is primarily driven by deep link redirect logic above
          return const SizedBox.shrink();
        },
      ),
      // Route for HomePage
      GoRoute(
        path: RouteNames.home,
        name: RouteNames.home,
        builder: (context, state) => const HomePage(),
      ),

      // Route for Devices List
      GoRoute(
        path: RouteNames.devices,
        name: RouteNames.devices,
        builder: (context, state) => const DevicesPage(),
        routes: [
          // Route for adding a device
          GoRoute(
            path: RouteNames.addDevice,
            name: RouteNames.addDevice,
            builder: (context, state) => const AddDevicePage(),
          ),

          // Route for a specific device by ID
          GoRoute(
            path: ':deviceId',
            name: RouteNames.deviceDetails,
            builder: (context, state) {
              final deviceId = state.pathParameters['deviceId'];
              if (deviceId == null) {
                throw ErrorDescription('Device ID is required');
              }
              return DeviceSettingsPage(deviceId: deviceId);
            },
            routes: [
              // data log route
              GoRoute(
                path: RouteNames.dataLog,
                name: RouteNames.dataLog,
                redirect: _requireDeveloperMode,
                builder: (context, state) {
                  final String deviceId = state.pathParameters['deviceId']!;
                  return DeviceLogPage(deviceId: deviceId);
                },
              ),
              GoRoute(
                path: RouteNames.sensorConfiguration,
                name: RouteNames.sensorConfiguration,
                redirect: _requireDeveloperMode,
                builder: (context, state) {
                  final String deviceId = state.pathParameters['deviceId']!;
                  return SensorConfigurationPage(deviceId: deviceId);
                },
              ),
              // Route for device settings
              GoRoute(
                path: 'settings',
                name: RouteNames.deviceSettings,
                builder: (context, state) {
                  final deviceId = state.pathParameters['deviceId'];
                  if (deviceId == null) {
                    throw ErrorDescription('Device ID is required');
                  }
                  return DeviceSettingsPage(deviceId: deviceId);
                },
                routes: [
                  GoRoute(
                    path: 'advanced',
                    name: RouteNames.advancedDeviceSettings,
                    builder: (_, state) => AdvancedDeviceSettingsPage(
                        deviceId: state.pathParameters['deviceId']!),
                  ),
                  // Route for time settings within device settings
                  GoRoute(
                    path: 'time-settings',
                    name: RouteNames.timeSettings,
                    builder: (context, state) {
                      final deviceId = state.pathParameters['deviceId'];
                      if (deviceId == null) {
                        throw ErrorDescription('Device ID is required');
                      }
                      return TimeSettingsPage(deviceId: deviceId);
                    },
                  ),
                  // Route for power mode settings within device settings
                  GoRoute(
                    path: 'power-mode-settings',
                    name: RouteNames.powerModeSettings,
                    builder: (context, state) {
                      final deviceId = state.pathParameters['deviceId'];
                      if (deviceId == null) {
                        throw ErrorDescription('Device ID is required');
                      }
                      return PowerModeSettingsPage(deviceId: deviceId);
                    },
                  ),
                  // Route for CO2 alert settings within device settings
                  GoRoute(
                    path: 'screen-settings',
                    name: RouteNames.screenSettings,
                    builder: (context, state) {
                      final deviceId = state.pathParameters['deviceId'];
                      if (deviceId == null) {
                        throw ErrorDescription('Device ID is required');
                      }
                      return DeviceScreenSettingsPage(deviceId: deviceId);
                    },
                  ),
                  GoRoute(
                    path: 'slim-led-settings',
                    name: RouteNames.slimLedSettings,
                    builder: (context, state) {
                      final deviceId = state.pathParameters['deviceId'];
                      if (deviceId == null) {
                        throw ErrorDescription('Device ID is required');
                      }
                      return SlimLedSettingsPage(deviceId: deviceId);
                    },
                  ),
                  GoRoute(
                    path: 'slim-status-led',
                    name: RouteNames.slimStatusLed,
                    builder: (context, state) {
                      final deviceId = state.pathParameters['deviceId'];
                      if (deviceId == null) {
                        throw ErrorDescription('Device ID is required');
                      }
                      return SlimStatusPage(deviceId: deviceId);
                    },
                  ),
                  // Route for recalibrate settings within device settings
                  GoRoute(
                    path: 'recalibrate-settings',
                    name: RouteNames.recalibrateSettings,
                    builder: (context, state) {
                      final deviceId = state.pathParameters['deviceId'];
                      if (deviceId == null) {
                        throw ErrorDescription('Device ID is required');
                      }
                      return RecalibrateDevicePage(deviceId: deviceId);
                    },
                  ),
                  // Route for do not disturb settings within device settings
                  GoRoute(
                    path: 'do-not-disturb-settings',
                    name: RouteNames.doNotDisturbSettings,
                    builder: (context, state) {
                      final deviceId = state.pathParameters['deviceId'];
                      if (deviceId == null) {
                        throw ErrorDescription('Device ID is required');
                      }
                      return DndSettingsPage(deviceId: deviceId);
                    },
                  ),
                  // Route for device update settings within device settings
                  GoRoute(
                    path: 'device-update',
                    name: RouteNames.deviceUpdate,
                    builder: (context, state) {
                      final deviceId = state.pathParameters['deviceId'];
                      if (deviceId == null) {
                        throw ErrorDescription('Device ID is required');
                      }
                      return DeviceUpdatePage(deviceId: deviceId);
                    },
                  ),
                  // Route for advanced alarm settings within device settings
                  GoRoute(
                    path: 'advanced-alarm-settings',
                    name: RouteNames.advancedAlarmSettings,
                    builder: (context, state) {
                      final deviceId = state.pathParameters['deviceId'];
                      if (deviceId == null) {
                        throw ErrorDescription(
                            'Device ID is required for advanced alarms');
                      }
                      return AdvancedAlarmSettingsPage(deviceId: deviceId);
                    },
                  ),
                  // Route for notification settings within device settings
                  GoRoute(
                    path: 'notification-settings',
                    name: RouteNames.notificationSettings,
                    builder: (context, state) {
                      final deviceId = state.pathParameters['deviceId'];
                      if (deviceId == null) {
                        throw ErrorDescription(
                            'Device ID is required for notification settings');
                      }
                      return NotificationSettingsPage(deviceId: deviceId);
                    },
                    routes: [
                      GoRoute(
                        path: 'advanced',
                        name: RouteNames.notificationAdvancedSettings,
                        builder: (context, state) {
                          final deviceId = state.pathParameters['deviceId']!;
                          return NotificationAdvancedSettingsPage(
                              deviceId: deviceId);
                        },
                      ),
                    ],
                  ),
                  // Notification history and event detail
                  GoRoute(
                    path: 'notification-history',
                    name: RouteNames.notificationHistory,
                    builder: (context, state) {
                      final deviceId = state.pathParameters['deviceId']!;
                      return NotificationHistoryPage(deviceId: deviceId);
                    },
                    routes: [
                      GoRoute(
                        path: ':eventId',
                        name: RouteNames.ventilationEventDetail,
                        builder: (context, state) {
                          final deviceId = state.pathParameters['deviceId']!;
                          final eventId = state.pathParameters['eventId']!;
                          return VentilationEventDetailPage(
                              deviceId: deviceId, eventId: eventId);
                        },
                      ),
                    ],
                  ),
                  // Route for find my device settings within device settings
                  GoRoute(
                    name: RouteNames.findMyDevice,
                    path: RouteNames.findMyDevice,
                    builder: (context, state) {
                      final deviceId = state.pathParameters['deviceId'];

                      if (deviceId == null) {
                        throw ErrorDescription('Device ID is required');
                      }

                      return FindMyDevicePage(deviceId: deviceId);
                    },
                  ),
                ],
              ),
              // Route for device graph
              GoRoute(
                path: 'graph',
                name: RouteNames.deviceGraph,
                builder: (context, state) {
                  final deviceId = state.pathParameters['deviceId'];
                  if (deviceId == null) {
                    throw ErrorDescription('Device ID is required');
                  }
                  return DeviceGraphPage(deviceId: deviceId);
                },
              ),
            ],
          ),
        ],
      ),
      // Other routes (app setup, privacy policy, latest news, etc.)
      GoRoute(
        name: RouteNames.appSetup,
        path: RouteNames.appSetup,
        builder: (context, state) => const AppSetupPage(),
      ),
      GoRoute(
        name: RouteNames.solutions,
        path: RouteNames.solutions,
        builder: (context, state) => const SolutionsPage(),
      ),
      GoRoute(
        name: RouteNames.appUpdates,
        path: RouteNames.appUpdates,
        builder: (context, state) => const AppUpdatesPage(),
      ),
      GoRoute(
        name: RouteNames.privacyPolicy,
        path: RouteNames.privacyPolicy,
        builder: (context, state) => const PrivacyPolicyPage(),
      ),
      GoRoute(
        name: RouteNames.latestNews,
        path: RouteNames.latestNews,
        builder: (context, state) => const LatestNewsPage(),
      ),

      // Report Issue route
      GoRoute(
        name: RouteNames.reportIssue,
        path: RouteNames.reportIssue,
        builder: (context, state) => const ReportIssuePage(),
      ),

      // Factory Test route (hidden)
      GoRoute(
        name: RouteNames.factoryTest,
        redirect: _requireDeveloperMode,
        path: RouteNames.factoryTest,
        builder: (context, state) => const FactoryTestWrapper(),
      ),
    ],
  );
}
