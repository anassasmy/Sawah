import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';

import '../services/notifications_service.dart';

/// Runs when a notification arrives while the app is closed or in the background.
/// Android shows the notification by itself, so nothing else is needed here.
@pragma('vm:entry-point')
Future<void> firebaseBackgroundMessageHandler(RemoteMessage message) async {}

/// Trip notifications with Firebase Cloud Messaging (FCM).
///
/// Everyone with Notifications on is subscribed to the topic "trip-updates".
/// To send one: Firebase Console > Messaging > New campaign > Notifications >
/// Target: Topic "trip-updates".
class FcmNotificationsService implements NotificationsService {
  FcmNotificationsService({FirebaseMessaging? messaging})
      : _messaging = messaging ?? FirebaseMessaging.instance;

  static const String topic = 'trip-updates';

  final FirebaseMessaging _messaging;

  @override
  Future<void> init() async {
    FirebaseMessaging.onBackgroundMessage(firebaseBackgroundMessageHandler);
    await _messaging.requestPermission();

    // While the app is open, Android doesn't show the notification, so show a SnackBar.
    FirebaseMessaging.onMessage.listen((message) {
      final title = message.notification?.title ?? 'Tour Guide';
      final body = message.notification?.body ?? '';
      appMessengerKey.currentState?.showSnackBar(
        SnackBar(content: Text(body.isEmpty ? title : '$title\n$body')),
      );
    });
  }

  @override
  Future<void> setEnabled(bool enabled) async {
    try {
      if (enabled) {
        await _messaging.subscribeToTopic(topic);
      } else {
        await _messaging.unsubscribeFromTopic(topic);
      }
    } catch (_) {
      // No internet: it will be tried again next time the app opens.
    }
  }
}
