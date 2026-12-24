import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sixvalley_vendor_app/helper/booking_fetch_helper.dart';
import 'package:sixvalley_vendor_app/helper/booking_refresh_notifier.dart';
import 'package:sixvalley_vendor_app/provider/notification_provider.dart';
import 'package:sixvalley_vendor_app/provider/profile_provider.dart';
import 'package:sixvalley_vendor_app/utill/app_constants.dart';
import 'package:sixvalley_vendor_app/view/screens/Subcriptionplans/MyBookingDetails.dart';
import 'package:sixvalley_vendor_app/view/screens/order/order_details_screen.dart';

import '../main.dart';

class NotificationPayload {
  final String? title;
  final String? body;
  final String? orderId;
  final String? bookingId;
  final String? image;

  const NotificationPayload({
    this.title,
    this.body,
    this.orderId,
    this.bookingId,
    this.image,
  });

  String get encoded {
    if (bookingId != null && bookingId!.isNotEmpty) {
      return jsonEncode({'type': 'booking', 'bookingId': bookingId});
    }
    return orderId ?? '';
  }

  bool get hasContent =>
      (title != null && title!.trim().isNotEmpty) ||
      (body != null && body!.trim().isNotEmpty);
}

class MyNotification {
  // New channel id so Android picks up the custom sound on devices that
  // already had the old channel (channel sound cannot be changed later).
  static const String channelId = 'ejy_vendor_notifications_v2';
  static const String channelName = 'Ejy Vendor Notifications';
  static const String channelDescription =
      'Order, booking and account notifications';
  static const String androidSoundName = 'business_ringer_lucky';
  static const String iosSoundName = 'business_ringer_lucky.mp3';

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
        final payload = notificationResponse.payload;
        if (payload != null &&
            (payload.contains('booking') || payload.startsWith('{'))) {
          _refreshBookingsFromNotification();
        }
        _openFromPayload(payload);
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
          sound: RawResourceAndroidNotificationSound(androidSoundName),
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

  static bool _isBookingRelated(RemoteMessage message) {
    final data = message.data;
    final bookingId = data['booking_id']?.toString() ??
        data['bookingId']?.toString();
    if (bookingId != null &&
        bookingId.isNotEmpty &&
        bookingId != 'null') {
      return true;
    }
    final type = (data['type'] ?? data['notification_type'] ?? '')
        .toString()
        .toLowerCase();
    if (type.contains('booking') || type.contains('service')) return true;
    final title = (message.notification?.title ?? data['title'] ?? '')
        .toString()
        .toLowerCase();
    final body = (message.notification?.body ?? data['body'] ?? '')
        .toString()
        .toLowerCase();
    return title.contains('booking') ||
        body.contains('booking') ||
        title.contains('service') ||
        body.contains('service booking');
  }

  static void _refreshBookingsFromNotification() {
    BookingRefreshNotifier.notify();
    final context = Get.context;
    if (context == null) return;
    try {
      Provider.of<ProfileProvider>(context, listen: false).getSellerInfo();
    } catch (_) {}
  }

  static void _refreshNotificationsFromPush() {
    final context = Get.context;
    if (context == null) return;
    try {
      final provider =
          Provider.of<NotificationProvider>(context, listen: false);
      // Reload the list only if it has been opened; the count drives the badge.
      if (provider.notificationModel != null) {
        provider.refreshAll(context);
      } else {
        provider.getNotificationCount();
      }
    } catch (_) {}
  }

  static Future<void> _configureFirebaseMessaging(
      FlutterLocalNotificationsPlugin plugin) async {
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      if (kDebugMode) {
        print('FCM foreground: ${message.notification?.title} ${message.data}');
      }
      if (_isBookingRelated(message)) {
        _refreshBookingsFromNotification();
      }
      _refreshNotificationsFromPush();
      // iOS already shows notification messages in foreground via
      // setForegroundNotificationPresentationOptions.
      if (Platform.isIOS && message.notification != null) return;
      showNotification(message, plugin);
    });

    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      if (kDebugMode) {
        print('FCM opened from background: ${message.data}');
      }
      if (_isBookingRelated(message)) {
        _refreshBookingsFromNotification();
      }
      _refreshNotificationsFromPush();
      _openFromRemoteMessage(message);
    });

    final initialMessage =
        await FirebaseMessaging.instance.getInitialMessage();
    if (initialMessage != null) {
      if (kDebugMode) {
        print('FCM opened from terminated: ${initialMessage.data}');
      }
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_isBookingRelated(initialMessage)) {
          _refreshBookingsFromNotification();
        }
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
    final bookingId = data['booking_id']?.toString() ??
        data['bookingId']?.toString();
    final hasBooking = bookingId != null &&
        bookingId.isNotEmpty &&
        bookingId != 'null' &&
        (data.containsKey('booking_status') ||
            data.containsKey('booking_status_label') ||
            data.containsKey('booking_id') ||
            data.containsKey('bookingId'));
    String? orderId = hasBooking
        ? null
        : data['order_id']?.toString() ??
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
      bookingId: hasBooking ? bookingId : null,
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
    final encoded = payload.encoded;

    if (payload.image != null && payload.image!.isNotEmpty) {
      try {
        await showBigPictureNotificationHiddenLargeIcon(
          title,
          body,
          encoded,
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

    await showBigTextNotification(title, body, encoded, fln);
  }

  static void _openFromRemoteMessage(RemoteMessage message) {
    final payload = _parseMessage(message);
    _openFromPayload(payload.encoded);
  }

  static void _openFromPayload(String? raw) {
    if (raw == null || raw.isEmpty) return;
    if (raw.startsWith('{')) {
      try {
        final decoded = jsonDecode(raw);
        if (decoded is Map && decoded['type'] == 'booking') {
          _openBooking(decoded['bookingId']?.toString());
          return;
        }
      } catch (_) {}
    }
    final parsedId = int.tryParse(raw);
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

  static Future<void> _openBooking(String? bookingId) async {
    if (bookingId == null || bookingId.isEmpty) return;
    final navigator = Get.navigator;
    final context = Get.context;
    if (navigator == null) return;

    try {
      BookingRefreshNotifier.notify();
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString(AppConstants.token) ?? '';
      final booking = await BookingFetchHelper.findById(
        token: token,
        bookingId: bookingId,
      );
      if (booking == null) {
        BookingRefreshNotifier.notify();
        return;
      }
      await navigator.push(
        MaterialPageRoute(
          builder: (_) => BookingDetailsScreen(bookingData: booking),
        ),
      );
      BookingRefreshNotifier.notify();
      if (context != null && context.mounted) {
        await Provider.of<ProfileProvider>(context, listen: false)
            .getSellerInfo();
      }
    } catch (e) {
      BookingRefreshNotifier.notify();
      if (kDebugMode) {
        print('Booking notification open failed: $e');
      }
    }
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
      sound: const RawResourceAndroidNotificationSound(androidSoundName),
      styleInformation: bigTextStyleInformation,
    );
    const iOSPlatformChannelSpecifics = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
      sound: iosSoundName,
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
      sound: const RawResourceAndroidNotificationSound(androidSoundName),
      styleInformation: bigPictureStyleInformation,
      importance: Importance.max,
    );
    const iOSPlatformChannelSpecifics = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
      sound: iosSoundName,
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
