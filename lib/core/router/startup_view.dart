import 'package:airspothealth/core/theme/app_theme.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

bool isAirspotLaunchLink(Uri uri) =>
    uri.scheme == 'airspothealth' &&
    const {'devices', 'map-handoff', 'restart-live-activity', 'open_map'}
        .contains(uri.host);

/// Keeps the latest platform location while services start and the destination
/// cannot yet read storage. The app router takes over after its first frame.
class StartupView extends StatefulWidget {
  const StartupView(
      {required this.ready,
      required this.router,
      required this.child,
      super.key});
  final Future<Uri?> ready;
  final GoRouter router;
  final Widget child;

  @override
  State<StartupView> createState() => _StartupViewState();
}

class _StartupViewState extends State<StartupView> with WidgetsBindingObserver {
  late final Uri _initialLocation;
  RouteInformation? _pendingLocation;
  bool _listening = true;

  @override
  void initState() {
    super.initState();
    _initialLocation = widget.router.routeInformationProvider.value.uri;
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  Future<bool> didPushRouteInformation(RouteInformation location) async {
    if (!location.uri.hasScheme || isAirspotLaunchLink(location.uri)) {
      _pendingLocation = location;
    }
    return true;
  }

  void _handoff(Uri? initialUri) {
    if (!mounted || !_listening) return;
    WidgetsBinding.instance.removeObserver(this);
    _listening = false;
    final fallback = _initialLocation == Uri(path: '/') ? initialUri : null;
    final location = _pendingLocation ??
        (fallback == null ? null : RouteInformation(uri: fallback));
    _pendingLocation = null;
    if (location != null &&
        (location.uri != _initialLocation || location.state != null)) {
      widget.router.routeInformationProvider.didPushRouteInformation(location);
    }
  }

  @override
  void dispose() {
    if (_listening) WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<Uri?>(
        future: widget.ready,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.done &&
              !snapshot.hasError) {
            if (_listening) {
              WidgetsBinding.instance
                  .addPostFrameCallback((_) => _handoff(snapshot.data));
            }
            return widget.child;
          }
          return MaterialApp(
              debugShowCheckedModeBanner: false,
              theme: AppTheme.theme,
              home: Scaffold(
                  body: Center(
                      child: snapshot.hasError
                          ? const Text(
                              'AirSpot could not start. Close and reopen the app.')
                          : const CircularProgressIndicator())));
        },
      );
}
