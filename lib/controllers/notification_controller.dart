import 'package:get/get.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import '../core/services/notification_service.dart';

class NotificationController extends GetxController {
  final FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;
  final NotificationService _notificationService = NotificationService();

  var notifications = <Map<String, dynamic>>[].obs;

  @override
  void onInit() {
    super.onInit();
    _requestPermission();
    _listenForNotifications();
  }

  void _requestPermission() async {
    NotificationSettings settings = await _firebaseMessaging.requestPermission();
    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
// 0
    } else {
// 0
    }
  }

  void _listenForNotifications() {
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      notifications.add(message.data);
    });

    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      notifications.add(message.data);
    });
  }

  // void sendNotificationToUser(String token, String title, String body) {
  //   _notificationService.sendPushNotification(token, title, body);
  // }
}
