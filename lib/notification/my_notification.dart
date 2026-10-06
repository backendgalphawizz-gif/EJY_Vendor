import 'dart:io';

import 'package:dio/dio.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sixvalley_vendor_app/utill/app_constants.dart';
import 'package:sixvalley_vendor_app/view/screens/order/order_details_screen.dart';

import '../main.dart';

class NotificationPayload {
  final String? title;
  final String? body;
  final String? orderId;
  final String? image;

  const NotificationPayload({
    this.title,
    this.body,
    this.orderId,
    this.image,
  });

  bool get hasContent =>
      (title != null && title!.trim().isNotEmpty) ||
      (body != null && body!.trim().isNotEmpty);
}

class MyNotification {
  static const String channelId = 'ejy_vendor_notifications';
  static const String channelName = 'Ejy Vendor Notifications';
  static const String channelDescription =
      'Order, booking and account notifications';

  static Future<void> initialize(
      FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin) async {
    await _bootstrapPlugin(flutterLocalNotificationsPlugin);
    await _configureFirebaseMessaging(flutterLocalNotificationsPlugin);
    await _requestPermissions(flutterLocalNotificationsPlugin);
  }

  static Future<void> _bootstrapPlugin(
      FlutterLocalNotificationsPlugin plugin) async {
    const androidInitialize =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const iOSInitialize = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );
    const initializationsSettings = InitializationSettings(
      android: androidInitialize,
      iOS: iOSInitialize,
    );

    await plugin.initialize(
      initializationsSettings,
      onDidReceiveNotificationResponse:
          (NotificationResponse notificationResponse) async {
        _openFromPayload(notificationResponse.payload);
      },
    );

    if (Platform.isAndroid) {
      final androidPlugin =
          plugin.resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>();
      await androidPlugin?.createNotificationChannel(
        const AndroidNotificationChannel(
          channelId,
          channelName,
          description: channelDescription,
          importance: Importance.max,
          playSound: true,
          enableVibration: true,
        ),
      );
    }
  }

  static Future<void> _requestPermissions(
      FlutterLocalNotificationsPlugin plugin) async {
    try {
      await FirebaseMessaging.instance.requestPermission(
        alert: true,
        badge: true,
        sound: true,
        provisional: false,
      );
    } catch (e) {
      if (kDebugMode) {
        print('FCM requestPermission failed: $e');
      }
    }

    if (Platform.isAndroid) {
      try {
        final androidPlugin =
            plugin.resolvePlatformSpecificImplementation<
                AndroidFlutterLocalNotificationsPlugin>();
        await androidPlugin?.requestNotificationsPermission();
      } catch (e) {
        if (kDebugMode) {
          print('Local notification permission failed: $e');
        }
      }
    }

    if (Platform.isIOS) {
      try {
        await FirebaseMessaging.instance
            .setForegroundNotificationPresentationOptions(
          alert: true,
          badge: true,
          sound: true,
        );
      } catch (_) {}
    }
  }

  static Future<void> _configureFirebaseMessaging(
      FlutterLocalNotificationsPlugin plugin) async {
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      if (kDebugMode) {
        print('FCM foreground: ${message.notification?.title} ${message.data}');
      }
      // iOS already shows notification messages in foreground via
      // setForegroundNotificationPresentationOptions.
      if (Platform.isIOS && message.notification != null) return;
      showNotification(message, plugin);
    });

    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      if (kDebugMode) {
        print('FCM opened from background: ${message.data}');
      }
      _openFromRemoteMessage(message);
    });

    final initialMessage =
        await FirebaseMessaging.instance.getInitialMessage();
    if (initialMessage != null) {
      if (kDebugMode) {
        print('FCM opened from terminated: ${initialMessage.data}');
      }
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _openFromRemoteMessage(initialMessage);
      });
    }

    FirebaseMessaging.instance.onTokenRefresh.listen((token) {
      if (kDebugMode) {
        print('FCM token refreshed: $token');
      }
    });
  }

  static NotificationPayload _parseMessage(RemoteMessage message) {
    final data = message.data;
    final notification = message.notification;

    String? title = notification?.title ?? data['title']?.toString();
    String? body = notification?.body ?? data['body']?.toString();
    String? orderId = data['order_id']?.toString() ??
        data['orderId']?.toString() ??
        data['id']?.toString() ??
        notification?.titleLocKey;

    String? image = data['image']?.toString();
    if (image != null && image.isNotEmpty && !image.startsWith('http')) {
      image =
          '${AppConstants.baseUrl}/storage/app/public/notification/$image';
    }

    if (Platform.isAndroid) {
      image ??= notification?.android?.imageUrl;
    } else if (Platform.isIOS) {
      image ??= notification?.apple?.imageUrl;
    }

    if (image != null &&
        image.isNotEmpty &&
        !image.startsWith('http')) {
      image =
          '${AppConstants.baseUrl}/storage/app/public/notification/$image';
    }

    return NotificationPayload(
      title: title,
      body: body,
      orderId: orderId,
      image: image,
    );
  }

  static Future<void> showNotification(
    RemoteMessage message,
    FlutterLocalNotificationsPlugin fln,
  ) async {
    final payload = _parseMessage(message);
    if (!payload.hasContent) return;

    final title = payload.title ?? AppConstants.appName;
    final body = payload.body ?? '';
    final orderId = payload.orderId;

    if (payload.image != null && payload.image!.isNotEmpty) {
      try {
        await showBigPictureNotificationHiddenLargeIcon(
          title,
          body,
          orderId,
          payload.image!,
          fln,
        );
        return;
      } catch (e) {
        if (kDebugMode) {
          print('Big picture notification failed: $e');
        }
      }
    }

    await showBigTextNotification(title, body, orderId, fln);
  }

  static void _openFromRemoteMessage(RemoteMessage message) {
    final payload = _parseMessage(message);
    _openFromPayload(payload.orderId);
  }

  static void _openFromPayload(String? orderId) {
    if (orderId == null || orderId.isEmpty) return;
    final parsedId = int.tryParse(orderId);
    if (parsedId == null) return;

    final navigator = Get.navigator;
    if (navigator == null) return;

    navigator.push(
      MaterialPageRoute(
        builder: (context) => OrderDetailsScreen(
          orderModel: null,
          orderId: parsedId,
          orderType: 'default',
        ),
      ),
    );
  }

  static Future<void> showBigTextNotification(
    String? title,
    String body,
    String? orderID,
    FlutterLocalNotificationsPlugin fln,
  ) async {
    final bigTextStyleInformation = BigTextStyleInformation(
      body,
      htmlFormatBigText: true,
      contentTitle: title,
      htmlFormatContentTitle: true,
    );
    final androidPlatformChannelSpecifics = AndroidNotificationDetails(
      channelId,
      channelName,
      channelDescription: channelDescription,
      importance: Importance.max,
      priority: Priority.max,
      playSound: true,
      enableVibration: true,
      styleInformation: bigTextStyleInformation,
    );
    const iOSPlatformChannelSpecifics = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );
    final platformChannelSpecifics = NotificationDetails(
      android: androidPlatformChannelSpecifics,
      iOS: iOSPlatformChannelSpecifics,
    );
    await fln.show(
      DateTime.now().millisecondsSinceEpoch.remainder(100000),
      title,
      body,
      platformChannelSpecifics,
      payload: orderID,
    );
  }

  static Future<void> showBigPictureNotificationHiddenLargeIcon(
    String? title,
    String? body,
    String? orderID,
    String image,
    FlutterLocalNotificationsPlugin fln,
  ) async {
    final largeIconPath = await _downloadAndSaveFile(image, 'largeIcon');
    final bigPicturePath = await _downloadAndSaveFile(image, 'bigPicture');
    final bigPictureStyleInformation = BigPictureStyleInformation(
      FilePathAndroidBitmap(bigPicturePath),
      hideExpandedLargeIcon: true,
      contentTitle: title,
      htmlFormatContentTitle: true,
      summaryText: body,
      htmlFormatSummaryText: true,
    );
    final androidPlatformChannelSpecifics = AndroidNotificationDetails(
      channelId,
      channelName,
      channelDescription: channelDescription,
      largeIcon: FilePathAndroidBitmap(largeIconPath),
      priority: Priority.max,
      playSound: true,
      enableVibration: true,
      styleInformation: bigPictureStyleInformation,
      importance: Importance.max,
    );
    const iOSPlatformChannelSpecifics = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );
    final platformChannelSpecifics = NotificationDetails(
      android: androidPlatformChannelSpecifics,
      iOS: iOSPlatformChannelSpecifics,
    );
    await fln.show(
      DateTime.now().millisecondsSinceEpoch.remainder(100000),
      title,
      body,
      platformChannelSpecifics,
      payload: orderID,
    );
  }

  static Future<String> _downloadAndSaveFile(
      String url, String fileName) async {
    final directory = await getApplicationDocumentsDirectory();
    final filePath = '${directory.path}/$fileName';
    final response = await Dio()
        .get(url, options: Options(responseType: ResponseType.bytes));
    final file = File(filePath);
    await file.writeAsBytes(response.data);
    return filePath;
  }
}

@pragma('vm:entry-point')
Future<void> myBackgroundMessageHandler(RemoteMessage message) async {
  WidgetsFlutterBinding.ensureInitialized();
  if (Firebase.apps.isEmpty) {
    await Firebase.initializeApp();
  }

  if (kDebugMode) {
    print('FCM background: ${message.notification?.title} ${message.data}');
  }

  final plugin = FlutterLocalNotificationsPlugin();
  await MyNotification._bootstrapPlugin(plugin);

  final isDataOnly = message.notification == null && message.data.isNotEmpty;
  if (isDataOnly) {
    await MyNotification.showNotification(message, plugin);
  }
}
