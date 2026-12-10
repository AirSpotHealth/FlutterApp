import 'package:airspothealth/core/providers/device_provider_lifecycle.dart';
import 'package:airspothealth/core/router/app_router.dart';
import 'package:airspothealth/core/router/startup_view.dart';
import 'package:airspothealth/core/services/isar_service.dart';
import 'package:airspothealth/core/services/live_activity_service.dart';
import 'package:airspothealth/core/services/notification_service.dart';
import 'package:airspothealth/core/services/prefs_service.dart';
import 'package:airspothealth/core/services/ventilation_notification_coordinator.dart';
import 'package:airspothealth/core/theme/app_theme.dart';
import 'package:airspothealth/core/utils/constants.dart';
import 'package:airspothealth/core/utils/local_date_format.dart';
import 'package:airspothealth/core/widgets/ventilation_alert_card.dart';
import 'package:airspothealth/features/home/widgets/services_banner.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart' hide DateUtils;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:home_widget/home_widget.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:app_links/app_links.dart';
import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:flutter/services.dart'
    show MissingPluginException, PlatformException;

import 'firebase_options.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ProviderScope(
    retry: deviceProviderRetry,
    child: _Bootstrap(),
  ));
}

class _Bootstrap extends ConsumerStatefulWidget {
  const _Bootstrap();

  @override
  ConsumerState<_Bootstrap> createState() => _BootstrapState();
}

class _BootstrapState extends ConsumerState<_Bootstrap> {
  late final Future<Uri?> _ready = _initialize();

  Future<Uri?> _initialize() async {
    await _initializeServices();
    if (mounted) {
      await ref.read(ventilationCoordinatorProvider).drainPendingActions();
    }
    if (defaultTargetPlatform != TargetPlatform.iOS) return null;
    // An iOS scene plugin may consume the cold-launch URL before Flutter's
    // navigation channel sees it. AppLinks retains that URL for this launch.
    try {
      final uri = await AppLinks().getInitialLink();
      return uri != null && isAirspotLaunchLink(uri) ? uri : null;
    } on MissingPluginException {
      return null;
    } on PlatformException {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) => StartupView(
        ready: _ready,
        router: AppRouter.router,
        child: const AirspotApp(),
      );
}

Future<void> _initializeServices() async {
  // Initialize other services in parallel
  await [
    Supabase.initialize(
      url: Constants.supabaseUrl,
      publishableKey: Constants.supabaseAnonKey,
    ),
    IsarService().initialize(),
    PrefsService().initialize(),
    LocalDateFormat().initialize(),
    _initializeNotifications(),
    _initializeHomeWidget(),
  ].wait;

  // Clean up stale Live Activities IMMEDIATELY before BLE connects
  // This prevents race condition where new Live Activities are created before cleanup
  await _cleanupStaleNotifications();
}

Future<void> _initializeNotifications() async {
  // Initialize Firebase first (required by NotificationService)
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    debugPrint('✅ Firebase initialized successfully');
  } catch (e) {
    debugPrint('❌ Firebase initialization failed: $e');
  }

  await NotificationService.initNotification();
}

Future<void> _cleanupStaleNotifications() async {
  try {
    debugPrint(
        '🧹 Startup: Removing stale Live Activities from previous app session');

    // Since BLE devices disconnect when app is killed, any Live Activities
    // from previous session are showing stale "connected" data
    // Remove them BEFORE BLE auto-connect happens (which triggers in bluetoothStateProvider)
    await LiveActivityService().endLiveActivity();

    debugPrint(
        '✅ Stale Live Activities cleared - fresh ones will be created on device reconnection');
  } catch (e) {
    debugPrint('❌ Error during startup notification cleanup: $e');
  }
}

Future<void> _initializeHomeWidget() async {
  try {
    // Configure Home Widget with App Group
    await HomeWidget.setAppGroupId(Constants.appGroupId);
    debugPrint(
        '✅ Home Widget initialized with App Group: ${Constants.appGroupId}');
  } catch (e) {
    debugPrint('❌ Failed to initialize Home Widget: $e');
  }
}

class AirspotApp extends ConsumerStatefulWidget {
  const AirspotApp({super.key});

  @override
  ConsumerState<AirspotApp> createState() => _AirspotAppState();
}

class _AirspotAppState extends ConsumerState<AirspotApp>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ref.read(ventilationCoordinatorProvider).onAppResumed();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);

    debugPrint('App lifecycle state changed: $state');

    switch (state) {
      case AppLifecycleState.resumed:
        // App came to foreground - clean up stale notifications
        // and restart missing live activities
        _handleAppResumed();
        break;

      case AppLifecycleState.paused:
        // App is about to go to background or be terminated
        // Note: This doesn't mean app is killed, just backgrounded
        debugPrint('App paused - devices will disconnect if app is killed');
        break;

      case AppLifecycleState.detached:
        // App is about to be terminated (killed by system or user)
        // Since BLE devices disconnect when app is killed, remove all Live Activities
        _handleAppTermination();
        break;

      case AppLifecycleState.inactive:
        // App is inactive (transitioning between states)
        break;

      case AppLifecycleState.hidden:
        // App window is hidden
        break;
    }
  }

  void _handleAppResumed() {
    debugPrint('App resumed - checking for missing Live Activities');

    // Check and restart any missing Live Activities for connected devices
    // This handles edge cases where toggle is ON but notification isn't showing
    LiveActivityService().checkAndRestartMissingLiveActivities();

    // Apply Remind/Done chosen on a notification while we were backgrounded.
    ref.read(ventilationCoordinatorProvider).onAppResumed();
  }

  void _handleAppTermination() {
    debugPrint(
        'App being terminated - removing all Live Activities/notifications');
    debugPrint('Reason: BLE devices disconnect when app is killed');

    try {
      // End all Live Activities since devices will disconnect anyway
      LiveActivityService().endLiveActivity();
      debugPrint(
          '✅ All Live Activities/notifications removed on app termination');
    } catch (e) {
      debugPrint('❌ Error removing Live Activities on termination: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      theme: AppTheme.theme,
      routerConfig: AppRouter.router,
      debugShowCheckedModeBanner: false,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: const TextScaler.linear(1.0),
        ),
        child: Stack(
          children: [
            child!,
            const Align(
              alignment: Alignment.topCenter,
              child: VentilationAlertCard(),
            ),
            const Align(
              alignment: Alignment.bottomCenter,
              child: ServicesBanner(),
            ),
          ],
        ),
      ),
    );
  }
}
