import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:crypto/crypto.dart';

import 'package:airspothealth/core/models/ventilation_level.dart';
import 'package:airspothealth/core/services/ventilation_action_handler.dart';
import 'package:airspothealth/core/theme/app_colors.dart';
import 'package:airspothealth/core/utils/extensions.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:url_launcher/url_launcher.dart';

class NotificationService {
  static final FlutterLocalNotificationsPlugin _notificationsPlugin =
      FlutterLocalNotificationsPlugin();

  static final FirebaseMessaging _firebaseMessaging =
      FirebaseMessaging.instance;

  static String? _fcmRegistrationId;
  static StreamSubscription<String>? _onRegisteredSubscription;

  static void checkNotificationPermission() async {
    // For iOS, permission is requested during initialization or first notification.
    // For Android 13+, explicit permission is needed.
    // This method might need to be called before showing notifications on Android 13+.
    // Or, we can request permission during initNotification for simplicity.
    // For now, let's assume permissions are handled or will be handled.
    // The plugin itself handles checking if notifications are allowed.
    // If specific permission check UI is needed, platform-specific code might be required.
    // print("Permissions should be checked/requested if needed.");
  }

  static Future<bool> initNotification() async {
    const AndroidInitializationSettings androidInitializationSettings =
        AndroidInitializationSettings(
            '@drawable/ic_notification'); // Proper notification icon

    final DarwinInitializationSettings darwinInitializationSettings =
        DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
      notificationCategories: _ventilationCategories(),
    );

    final InitializationSettings initializationSettings =
        InitializationSettings(
      android: androidInitializationSettings,
      iOS: darwinInitializationSettings,
      macOS: darwinInitializationSettings,
    );

    // Create Android Notification Channels
    const AndroidNotificationChannel alertsChannel = AndroidNotificationChannel(
      'alerts', // id
      'Alerts', // name
      description: 'Notification for announcements & blogs', // description
      importance: Importance.high,
      playSound: true,
      ledColor: AppColors.primaryColorDark,
      enableVibration: false,
    );

    // Ventilation event alerts (smart notifications). Vibration is driven by
    // VibrationPatternService so the pattern can scale with the state.
    const AndroidNotificationChannel ventilationChannel =
        AndroidNotificationChannel(
      ventilationChannelId,
      'Ventilation alerts',
      description:
          'Prompts when ventilation deteriorates or improves, with actions',
      importance: Importance.high,
      playSound: true,
      enableVibration: false,
    );

    // Legacy channel kept for one release so users' channel settings persist.
    const AndroidNotificationChannel co2Channel = AndroidNotificationChannel(
      'co2_notifications', // id - separate from FCM
      'CO₂ Notifications', // name
      description: 'High CO₂ level notifications', // description
      importance: Importance.max,
      playSound:
          true, // Enable sound by default - mobile ring settings will control it
      ledColor: AppColors.brandColorRed,
      enableVibration: false, // We use custom vibration patterns
    );

    await _notificationsPlugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(alertsChannel);

    await _notificationsPlugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(co2Channel);

    await _notificationsPlugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(ventilationChannel);

    // Request permission for Android 13+
    await _notificationsPlugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();

    // Initialize Firebase Messaging
    try {
      await initFirebaseMessaging();
    } catch (e) {
      debugPrint('Firebase initialization failed: $e');
      // Continue even if Firebase fails
    }

    // For iOS, permissions are requested via DarwinInitializationSettings.
    // For older Android versions, permissions are granted at install time.

    final bool? initialized = await _notificationsPlugin.initialize(
      settings: initializationSettings,
      onDidReceiveNotificationResponse: onDidReceiveNotificationResponse,
      onDidReceiveBackgroundNotificationResponse:
          ventilationBackgroundNotificationResponse,
    );

    // A notification action may have launched the app from a killed state.
    try {
      final launch = await _notificationsPlugin.getNotificationAppLaunchDetails();
      final response = launch?.notificationResponse;
      if (launch?.didNotificationLaunchApp == true && response != null) {
        await VentilationActionHandler.handle(response, background: false);
      }
    } catch (e) {
      debugPrint('Could not read notification launch details: $e');
    }

    // Check iOS notification permissions after initialization
    if (Platform.isIOS) {
      final iosImpl =
          _notificationsPlugin.resolvePlatformSpecificImplementation<
              IOSFlutterLocalNotificationsPlugin>();
      if (iosImpl != null) {
        final bool? permissions = await iosImpl.requestPermissions(
          alert: true,
          badge: true,
          sound: true,
        );
        debugPrint('📱 iOS notification permissions granted: $permissions');
      }
    }

    return initialized ?? false;
  }

  static Future<void> initFirebaseMessaging() async {
    // Android already requested this permission when creating its channels.
    final settings = Platform.isAndroid
        ? await _firebaseMessaging.getNotificationSettings()
        : await _firebaseMessaging.requestPermission(
            alert: true,
            badge: true,
            sound: true,
            provisional: false,
          );

    debugPrint(
        '📱 Firebase messaging permission status: ${settings.authorizationStatus}');
    debugPrint('📱 Alert setting: ${settings.alert}');
    debugPrint('📱 Badge setting: ${settings.badge}');
    debugPrint('📱 Sound setting: ${settings.sound}');

    // Register with FCM and listen for the Firebase Installation ID (FID)
    await _onRegisteredSubscription?.cancel();
    _onRegisteredSubscription =
        _firebaseMessaging.onRegistered.listen((String fid) {
      _fcmRegistrationId = fid;
      debugPrint('FCM Registration ID: $fid');
    });
    await _firebaseMessaging.register();

    // Handle foreground messages
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      debugPrint('Got a message whilst in the foreground!');
      debugPrint('Message data: ${message.data}');

      if (message.notification != null) {
        debugPrint(
            'Message also contained a notification: ${message.notification}');
        // Show local notification for foreground messages
        showNotificationFromFCM(message);
      }
    });

    // Handle background messages
    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

    // Handle notification taps when app is in background/terminated
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      debugPrint('A message opened the app: ${message.messageId}');
      _handleNotificationTap(message.data);
    });

    // Check if app was opened from a notification (when app was terminated)
    RemoteMessage? initialMessage =
        await _firebaseMessaging.getInitialMessage();
    if (initialMessage != null) {
      debugPrint('App opened from terminated state via notification');
      _handleNotificationTap(initialMessage.data);
    }
  }

  static final _chargingTimers = <String, Timer>{};
  static Future<void> _chargingQueue = Future.value();

  static void setChargingAlert(String deviceId, {String? deviceName}) {
    _chargingQueue = _chargingQueue.then((_) async {
      _chargingTimers.remove(deviceId)?.cancel();
      // Stable across launches, so a reconnect can clear an earlier alert.
      final digest = sha256.convert(utf8.encode('charging:$deviceId')).bytes;
      final id = 0x40000000 |
          (ByteData.sublistView(Uint8List.fromList(digest)).getUint32(0) & 0x3fffffff);
      if (deviceName == null) {
        await _notificationsPlugin.cancel(id: id);
        return;
      }
      await _showChargingStarted(id, deviceName);
      _chargingTimers[deviceId] = Timer(const Duration(seconds: 8), () {
        setChargingAlert(deviceId);
      });
    }).catchError((Object error) {
      debugPrint('Could not update charging alert: $error');
    });
  }

  static Future<void> _showChargingStarted(int id, String deviceName) async {
    Directory? directory;
    try {
      final image =
          await rootBundle.load('assets/images/charging_bolt.jpg');
      directory = await (await getTemporaryDirectory()).createTemp('charging-');
      final file = File('${directory.path}/charging-bolt.jpg');
      await file.writeAsBytes(
          image.buffer.asUint8List(image.offsetInBytes, image.lengthInBytes));
      await _notificationsPlugin.show(
        id: id,
        title: deviceName,
        body: 'Charging',
        notificationDetails: NotificationDetails(
            iOS: DarwinNotificationDetails(
          presentBanner: true,
          presentList: true,
          presentBadge: false,
          attachments: [
            DarwinNotificationAttachment(file.path,
                identifier: 'charging-bolt', hideThumbnail: false),
          ],
        )),
      );
    } finally {
      if (directory != null && await directory.exists()) {
        await directory.delete(recursive: true);
      }
    }
  }

  static Future<void> showNotification({
    required String title,
    required String body,
    Map<String, String>? payload,
    String?
        statusBarIcon, // Note: flutter_local_notifications uses a single icon for Android.
    // It's typically set in AndroidInitializationSettings.
    // Customizing per notification is limited.
    String? suffixIcon, // Note: largeIcon is supported on Android.
  }) async {
    // Dismiss previous notifications if that's the desired behavior.
    // For 'alerts' channel, this would mean cancelling all notifications.
    await _notificationsPlugin
        .cancelAll(); // Or cancel by a specific ID if known

    const AndroidNotificationDetails androidNotificationDetails =
        AndroidNotificationDetails(
      'alerts', // Channel ID
      'Alerts', // Channel name
      channelDescription: 'Notification tests as alerts',
      importance: Importance.high,
      priority: Priority.high,
      playSound: true,
      largeIcon: DrawableResourceAndroidBitmap(
          '@drawable/ic_launcher_foreground'), // Colorful logo
      color: AppColors.primaryColor,
      ledColor: AppColors.primaryColorDark,
      ledOnMs: 1000,
      ledOffMs: 500,
    );

    const DarwinNotificationDetails darwinNotificationDetails =
        DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const NotificationDetails notificationDetails = NotificationDetails(
      android: androidNotificationDetails,
      iOS: darwinNotificationDetails,
      macOS: darwinNotificationDetails,
    );

    await _notificationsPlugin.show(
      id: DateTime.now()
          .millisecondsSinceEpoch
          .limitToBitSize(31), // ID must be a 32-bit int
      title: title,
      body: body,
      notificationDetails: notificationDetails,
      payload: payload?.toString(), // Payload needs to be a String
    );
  }

  /// Callback for when a notification is tapped (for local notifications)
  static void onDidReceiveNotificationResponse(
      NotificationResponse notificationResponse) async {
    if (await VentilationActionHandler.handle(notificationResponse,
        background: false)) {
      return;
    }
    final String? payload = notificationResponse.payload;
    if (payload != null) {
      debugPrint('notification payload: $payload');
      // If payload is a URL, open it
      if (payload.startsWith('http://') || payload.startsWith('https://')) {
        _openUrl(payload);
      }
      // You can add more payload handling logic here
    }
  }

  /// Handle notification tap with FCM data
  static void _handleNotificationTap(Map<String, dynamic> data) {
    debugPrint('Handling notification tap with data: $data');

    // Check if there's a URL in the data payload
    if (data.containsKey('url')) {
      final String url = data['url'];
      _openUrl(url);
    }
  }

  /// Open URL in browser
  static Future<void> _openUrl(String url) async {
    try {
      final Uri uri = Uri.parse(url);
      if (await canLaunchUrl(uri)) {
        await launchUrl(
          uri,
          mode: LaunchMode.externalApplication, // Opens in external browser
        );
        debugPrint('Opened URL: $url');
      } else {
        debugPrint('Could not launch URL: $url');
      }
    } catch (e) {
      debugPrint('Error launching URL: $e');
    }
  }

  /// Show notification from FCM message with image support
  static Future<void> showNotificationFromFCM(RemoteMessage message) async {
    final notification = message.notification;
    final data = message.data;

    if (notification == null) return;

    final String title = notification.title ?? 'Notification';
    final String body = notification.body ?? '';
    final String? imageUrl = notification.android?.imageUrl ??
        notification.apple?.imageUrl ??
        data['image']; // Fallback to data payload
    final String? url = data['url']; // URL to open on tap

    // Download image if available
    String? imagePath;
    if (imageUrl != null && imageUrl.isNotEmpty) {
      imagePath = await _downloadAndSaveImage(imageUrl);
    }

    // Prepare notification details
    AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      'alerts',
      'Alerts',
      channelDescription: 'Notification alerts',
      importance: Importance.high,
      priority: Priority.high,
      playSound: true,
      largeIcon: const DrawableResourceAndroidBitmap(
          '@drawable/ic_launcher_foreground'), // Colorful logo
      color: AppColors.primaryColor,
      styleInformation: imagePath != null
          ? BigPictureStyleInformation(
              FilePathAndroidBitmap(imagePath),
              contentTitle: title,
              summaryText: body,
              htmlFormatContentTitle: true,
              htmlFormatSummaryText: true,
            )
          : BigTextStyleInformation(
              body,
              htmlFormatBigText: true,
              contentTitle: title,
              htmlFormatContentTitle: true,
            ),
    );

    DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
      attachments:
          imagePath != null ? [DarwinNotificationAttachment(imagePath)] : null,
    );

    NotificationDetails notificationDetails = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
      macOS: iosDetails,
    );

    await _notificationsPlugin.show(
      id: DateTime.now().millisecondsSinceEpoch.limitToBitSize(31),
      title: title,
      body: body,
      notificationDetails: notificationDetails,
      payload: url, // Pass URL as payload for tap handling
    );
  }

  /// Download and save image from URL for notification
  static Future<String?> _downloadAndSaveImage(String url) async {
    try {
      final http.Response response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        final Directory tempDir = await getTemporaryDirectory();
        final String fileName =
            'notification_${DateTime.now().millisecondsSinceEpoch}.jpg';
        final File file = File('${tempDir.path}/$fileName');
        await file.writeAsBytes(response.bodyBytes);
        debugPrint('Image downloaded and saved: ${file.path}');
        return file.path;
      } else {
        debugPrint('Failed to download image: ${response.statusCode}');
        return null;
      }
    } catch (e) {
      debugPrint('Error downloading image: $e');
      return null;
    }
  }

  static const ventilationChannelId = 'ventilation_alerts';

  /// One notification per device: reminders, escalations and recovery replace
  /// the previous one instead of stacking.
  static int ventilationNotificationId(String deviceId) =>
      deviceId.hashCode.limitToBitSize(30);

  /// iOS categories expose the action buttons in the expanded notification.
  /// Labels are fixed at initialisation, so they show the default intervals.
  static List<DarwinNotificationCategory> _ventilationCategories() {
    const fg = {DarwinNotificationActionOption.foreground};
    DarwinNotificationAction plain(String id, String title,
            {bool foreground = false}) =>
        DarwinNotificationAction.plain(id, title,
            options: foreground ? fg : const {});
    return [
      DarwinNotificationCategory(VentilationLevel.stuffy.iosCategoryId, actions: [
        plain(VentilationActionIds.takenAction,
            VentilationActionIds.takenActionLabel,
            foreground: true),
        plain(VentilationActionIds.remind, VentilationActionIds.remindLabel(10)),
      ]),
      DarwinNotificationCategory(VentilationLevel.better.iosCategoryId, actions: [
        plain(VentilationActionIds.whatCanIDo,
            VentilationActionIds.whatCanIDoLabel,
            foreground: true),
        plain(VentilationActionIds.remind, VentilationActionIds.remindLabel(10)),
      ]),
      DarwinNotificationCategory(VentilationLevel.poor.iosCategoryId, actions: [
        plain(VentilationActionIds.takenAction,
            VentilationActionIds.takenActionLabel,
            foreground: true),
        plain(VentilationActionIds.remind, VentilationActionIds.remindLabel(5)),
      ]),
      DarwinNotificationCategory(VentilationLevel.none.iosCategoryId, actions: [
        plain(VentilationActionIds.viewResult,
            VentilationActionIds.viewResultLabel,
            foreground: true),
        plain(VentilationActionIds.done, VentilationActionIds.doneLabel),
      ]),
    ];
  }

  /// Android action buttons for a state. Two primary actions at most.
  static List<AndroidNotificationAction> _androidActions(
    VentilationLevel level,
    VentilationNotificationKind kind, {
    required int reminderMinutes,
    required bool remindersEnabled,
  }) {
    AndroidNotificationAction ui(String id, String title) =>
        AndroidNotificationAction(id, title,
            showsUserInterface: true, cancelNotification: true);
    AndroidNotificationAction bg(String id, String title) =>
        AndroidNotificationAction(id, title,
            showsUserInterface: false, cancelNotification: true);
    final remind = remindersEnabled
        ? [bg(VentilationActionIds.remind,
            VentilationActionIds.remindLabel(reminderMinutes))]
        : <AndroidNotificationAction>[];
    if (kind == VentilationNotificationKind.recovery) {
      return [
        ui(VentilationActionIds.viewResult, VentilationActionIds.viewResultLabel),
        bg(VentilationActionIds.done, VentilationActionIds.doneLabel),
      ];
    }
    switch (level) {
      case VentilationLevel.better:
        return [
          ui(VentilationActionIds.whatCanIDo,
              VentilationActionIds.whatCanIDoLabel),
          ...remind,
        ];
      case VentilationLevel.stuffy:
      case VentilationLevel.poor:
      case VentilationLevel.none:
        return [
          ui(VentilationActionIds.takenAction,
              VentilationActionIds.takenActionLabel),
          ...remind,
        ];
    }
  }

  /// Show (or replace) the ventilation notification for a device.
  static Future<void> showVentilationNotification({
    required String deviceId,
    required String deviceName,
    required VentilationLevel level,
    required VentilationNotificationKind kind,
    required String title,
    required String body,
    required int reminderMinutes,
    required bool remindersEnabled,
    required String payload,
  }) async {
    final displayLevel =
        kind == VentilationNotificationKind.recovery ? VentilationLevel.none : level;
    final isHighPriority = level == VentilationLevel.poor &&
        kind != VentilationNotificationKind.recovery;

    final androidDetails = AndroidNotificationDetails(
      ventilationChannelId,
      'Ventilation alerts',
      channelDescription:
          'Prompts when ventilation deteriorates or improves, with actions',
      importance: Importance.high,
      priority: isHighPriority ? Priority.max : Priority.high,
      category: AndroidNotificationCategory.reminder,
      visibility: NotificationVisibility.public,
      playSound: true,
      enableVibration: false, // VibrationPatternService handles patterns
      autoCancel: true,
      color: displayLevel.color,
      colorized: false,
      subText: deviceName.isEmpty ? null : deviceName,
      largeIcon: DrawableResourceAndroidBitmap(displayLevel.androidLargeIcon),
      styleInformation: BigTextStyleInformation(body, contentTitle: title),
      actions: _androidActions(level, kind,
          reminderMinutes: reminderMinutes, remindersEnabled: remindersEnabled),
    );

    final darwinDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
      sound: 'default',
      categoryIdentifier: displayLevel.iosCategoryId,
      threadIdentifier: deviceId,
      interruptionLevel: isHighPriority
          ? InterruptionLevel.timeSensitive
          : InterruptionLevel.active,
    );

    try {
      await _notificationsPlugin.show(
        id: ventilationNotificationId(deviceId),
        title: title,
        body: body,
        notificationDetails: NotificationDetails(
          android: androidDetails,
          iOS: darwinDetails,
          macOS: darwinDetails,
        ),
        payload: payload,
      );
      debugPrint('Ventilation notification shown: $title / $body');
    } catch (e) {
      debugPrint('Error showing ventilation notification: $e');
    }
  }

  static Future<void> cancelVentilationNotification(String deviceId) async {
    try {
      await _notificationsPlugin.cancel(id: ventilationNotificationId(deviceId));
    } catch (e) {
      debugPrint('Error cancelling ventilation notification: $e');
    }
  }

  /// Check current notification permission status
  static Future<bool> checkNotificationPermissionStatus() async {
    if (Platform.isIOS) {
      final iosImpl =
          _notificationsPlugin.resolvePlatformSpecificImplementation<
              IOSFlutterLocalNotificationsPlugin>();
      if (iosImpl != null) {
        try {
          final bool? hasPermissions = await iosImpl.requestPermissions(
            alert: true,
            badge: true,
            sound: true,
          );
          debugPrint('📱 iOS notification permission status: $hasPermissions');
          return hasPermissions ?? false;
        } catch (e) {
          debugPrint('⚠️ Error checking iOS notification permissions: $e');
          return false;
        }
      }
    } else if (Platform.isAndroid) {
      final androidImpl =
          _notificationsPlugin.resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>();
      if (androidImpl != null) {
        try {
          final bool? hasPermissions =
              await androidImpl.areNotificationsEnabled();
          debugPrint(
              '📱 Android notification permission status: $hasPermissions');
          return hasPermissions ?? false;
        } catch (e) {
          debugPrint('⚠️ Error checking Android notification permissions: $e');
          return false;
        }
      }
    }
    return false;
  }

  /// Test notification to verify system is working
  static Future<void> showTestNotification() async {
    debugPrint('📱 Sending test notification...');

    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
      'co2_notifications',
      'CO₂ Notifications',
      channelDescription: 'High CO₂ level notifications',
      importance: Importance.high,
      priority: Priority.high,
      playSound: true,
      color: AppColors.brandColorRed,
    );

    const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
      sound: 'default',
      interruptionLevel: InterruptionLevel.timeSensitive,
    );

    const NotificationDetails notificationDetails = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
      macOS: iosDetails,
    );

    try {
      await _notificationsPlugin.show(
        id: 999999, // Unique test ID
        title: 'Test Notification',
        body: 'If you see this, notifications are working correctly!',
        notificationDetails: notificationDetails,
        payload: 'test',
      );
      debugPrint('✅ Test notification sent successfully');
    } catch (e) {
      debugPrint('❌ Error sending test notification: $e');
    }
  }

  /// Get FCM registration ID (Firebase Installation ID) for remote notifications
  static Future<String?> getFCMToken() async {
    if (_fcmRegistrationId != null) {
      return _fcmRegistrationId;
    }
    try {
      final fidFuture = _firebaseMessaging.onRegistered.first
          .timeout(const Duration(seconds: 10));
      await _firebaseMessaging.register();
      _fcmRegistrationId = await fidFuture;
      return _fcmRegistrationId;
    } catch (e) {
      debugPrint('Error getting FCM registration ID: $e');
      return null;
    }
  }

  /// Subscribe to a topic for remote notifications
  static Future<void> subscribeToTopic(String topic) async {
    try {
      await _firebaseMessaging.subscribeToTopic(topic);
      debugPrint('Subscribed to topic: $topic');
    } catch (e) {
      debugPrint('Error subscribing to topic: $e');
    }
  }

  /// Unsubscribe from a topic
  static Future<void> unsubscribeFromTopic(String topic) async {
    try {
      await _firebaseMessaging.unsubscribeFromTopic(topic);
      debugPrint('Unsubscribed from topic: $topic');
    } catch (e) {
      debugPrint('Error unsubscribing from topic: $e');
    }
  }
}

/// Background message handler - must be a top-level function
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  debugPrint('Handling a background message: ${message.messageId}');
  // Handle the message here
}
