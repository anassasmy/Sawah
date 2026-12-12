import 'package:flutter/material.dart';

/// Shows SnackBars from anywhere, e.g. when a notification arrives
/// while the app is open. Given to MaterialApp in app.dart.
final GlobalKey<ScaffoldMessengerState> appMessengerKey = GlobalKey<ScaffoldMessengerState>();

/// Turns trip notifications on or off.
/// [FcmNotificationsService] is the real one (Firebase Cloud Messaging).
abstract class NotificationsService {
  /// Asks for permission (once) and starts listening for notifications.
  Future<void> init();

  /// Called when the user switches Notifications in Settings.
  Future<void> setEnabled(bool enabled);
}

/// Test version that does nothing.
class MockNotificationsService implements NotificationsService {
  @override
  Future<void> init() async {}

  @override
  Future<void> setEnabled(bool enabled) async {}
}
