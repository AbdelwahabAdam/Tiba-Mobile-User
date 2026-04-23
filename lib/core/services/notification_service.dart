import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get/get.dart';
import 'dart:convert'; // Import json package

class NotificationService {
  final FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _localNotifications = FlutterLocalNotificationsPlugin();

  /// 🔹 **Initialize Firebase Notifications**

  /// 🔹 **Initialize Firebase Notifications**
  Future<void> init() async {
    // Request FCM permission
    NotificationSettings settings = await _firebaseMessaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    if (settings.authorizationStatus == AuthorizationStatus.denied) {
      Get.snackbar("Notifications", "Permission Denied!");
      return;
    }

    // Get FCM token
    String? token = await _firebaseMessaging.getToken();
// 0
    // Initialize local notifications
    const AndroidInitializationSettings androidSettings =
    AndroidInitializationSettings('launch_background'); // Set your app's background image or icon here

    final InitializationSettings initializationSettings =
    InitializationSettings(android: androidSettings);

    await _localNotifications.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) async {
        final payload = response.payload;
        print('Notification tapped: $payload'); // Debugging

        if (payload != null && payload.isNotEmpty) {
          try {
            // Parse the payload into a Map
            final Map<String, dynamic> data = json.decode(payload);

            // Get screen key (defaults to 'orders' if not available)
            String screen = data['screen'] ?? 'orders';

            // Handle image URL if available in the payload
            String? imageUrl = data['image']; // Get image URL if present
            if (imageUrl != null) {
              // Load the image or handle image display
// 0
            }

            // Navigate based on the screen key
            if (screen == 'orders') {
              Get.toNamed('/orders');
            } else {
// 0
              // Default navigation if the screen is unknown
              Get.toNamed('/orders');
            }
          } catch (e) {
            // In case the payload is not valid JSON, handle the error
// 0
            // Default to 'orders' if parsing fails
            Get.toNamed('/orders');
          }
        } else {
          // No payload found, default to 'orders'
          Get.toNamed('/orders');
        }
      },
    );

    // 🔹 Foreground: Handle notification when the app is in the foreground
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      _showNotification(message);
// 0
    });

    // 🔹 Background: Handle when the app is in the background
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      _handleMessageTap(message);
// 0
    });

    // 🔹 Terminated: Handle when the app is terminated
    RemoteMessage? initialMessage = await _firebaseMessaging.getInitialMessage();
    if (initialMessage != null) {
      _handleMessageTap(initialMessage);
    }
  }

  /// 🔹 **Initialize Local Notifications**
  // Future<void> _initLocalNotifications() async {
  //   const AndroidInitializationSettings androidSettings =
  //   AndroidInitializationSettings('@mipmap/ic_launcher');
  //
  //   final InitializationSettings settings = InitializationSettings(android: androidSettings);
  //
  //   await _localNotifications.initialize(
  //     settings,
  //     onDidReceiveNotificationResponse: (NotificationResponse response) {
  //       // Handle notification tap
  //       print("Notification Clicked: ${response.payload}");
  //     },
  //   );
  // }

  /// 🔹 **Show Notification**
  Future<void> _showNotification(RemoteMessage message) async {
    const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      "channel_id",
      "Notifications",
      importance: Importance.high,
      priority: Priority.high,
    );

    const NotificationDetails details = NotificationDetails(android: androidDetails);

    await _localNotifications.show(
      message.messageId.hashCode,
      message.notification?.title ?? "New Notification",
      message.notification?.body ?? "",
      details,
      payload: message.data.toString(),
    );
  }

  /// 🔹 **Handle Notification Click**
  Future<void> _handleMessageTap(RemoteMessage message) async {
    final screen = message.data['screen'] ?? 'orders';  // Default to 'orders'
// 0
    // Wait a little to ensure GetMaterialApp is fully initialized
    await Future.delayed(Duration(milliseconds: 300));

    if (screen == 'orders') {
      Get.toNamed('/orders');
    } else {
// 0
    }
  }


}
