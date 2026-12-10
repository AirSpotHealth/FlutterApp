import 'dart:async';
import 'package:airspothealth/core/router/startup_view.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets(
      'startup retains the last incoming URL, then hands platform navigation to the router',
      (tester) async {
    final ready = Completer<Uri?>();
    final router = GoRouter(routes: [
      GoRoute(path: '/', builder: (context, state) => const Text('Home')),
      GoRoute(
          path: '/devices/:id',
          builder: (_, state) => Text(
              '${state.pathParameters['id']} ${state.uri.queryParameters['view']}')),
    ]);
    addTearDown(router.dispose);
    Future<void> open(String url) async {
      const codec = JSONMethodCodec();
      final reply =
          await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
        'flutter/navigation',
        codec.encodeMethodCall(
            MethodCall('pushRouteInformation', {'location': url})),
        null,
      );
      expect(codec.decodeEnvelope(reply!), isTrue);
    }

    await tester.pumpWidget(StartupView(
        ready: ready.future,
        router: router,
        child: MaterialApp.router(routerConfig: router)));
    await open('/devices/screen?view=graph');
    await open('/devices/slim?view=settings');
    await open('airspothealth://login-callback?code=test');
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('slim settings'), findsNothing);
    ready.complete(Uri.parse('/devices/older?view=graph'));
    await tester.pumpAndSettle();
    expect(find.text('slim settings'), findsOneWidget);
    await open('/devices/screen?view=graph');
    await tester.pumpAndSettle();
    expect(find.text('screen graph'), findsOneWidget);
  });
  testWidgets(
      'uses the cached cold-launch URL when iOS consumes it before Flutter',
      (tester) async {
    final link =
        Uri.parse('airspothealth://devices/bedroom/settings?from=widget');
    expect(isAirspotLaunchLink(link), isTrue);
    expect(isAirspotLaunchLink(Uri.parse('airspothealth://login-callback')),
        isFalse);
    expect(isAirspotLaunchLink(Uri.parse('https://devices/x')), isFalse);
    final router = GoRouter(routes: [
      GoRoute(path: '/', builder: (context, state) => const Text('Home')),
      GoRoute(
          path: '/bedroom/settings',
          builder: (context, state) =>
              Text(state.uri.queryParameters['from']!)),
    ]);
    addTearDown(router.dispose);
    await tester.pumpWidget(StartupView(
        ready: Future.value(link),
        router: router,
        child: MaterialApp.router(routerConfig: router)));
    await tester.pumpAndSettle();
    expect(find.text('widget'), findsOneWidget);
  });
  testWidgets(
      'a native initial route runs once when the plugin retains the same link',
      (tester) async {
    final link = Uri.parse('airspothealth://devices/bedroom/settings');
    tester.binding.platformDispatcher.defaultRouteNameTestValue =
        link.toString();
    addTearDown(
        tester.binding.platformDispatcher.clearDefaultRouteNameTestValue);
    var visits = 0;
    final router = GoRouter(routes: [
      GoRoute(path: '/', builder: (context, state) => const Text('Home')),
      GoRoute(
          path: '/bedroom/settings',
          redirect: (context, state) {
            visits++;
            return null;
          },
          builder: (context, state) => const Text('Settings')),
    ]);
    addTearDown(router.dispose);
    await tester.pumpWidget(StartupView(
        ready: Future.value(link),
        router: router,
        child: MaterialApp.router(routerConfig: router)));
    await tester.pumpAndSettle();
    expect(find.text('Settings'), findsOneWidget);
    expect(visits, 1);
  });
}
