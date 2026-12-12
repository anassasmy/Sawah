import 'dart:async';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:geolocator/geolocator.dart';

import '../../features/places/data/place.dart';
import '../services/proximity_service.dart';

/// "You're near Karnak Temple": watches the location while the app is open
/// (geolocator) and shows a phone notification (flutter_local_notifications)
/// when the user is within [nearbyMeters] of a place.
class GeoProximityService implements ProximityService {
  /// How close counts as "near", in meters.
  static const double nearbyMeters = 1000;

  final FlutterLocalNotificationsPlugin _notifications = FlutterLocalNotificationsPlugin();
  StreamSubscription<Position>? _subscription;
  List<Place> _places = const [];
  bool _notificationsReady = false;

  /// Places already announced, so each one is only announced once per app run.
  final Set<String> _announced = {};

  @override
  void setPlaces(List<Place> places) => _places = places;

  @override
  Future<bool> start() async {
    if (_subscription != null) return true;

    // 1. Location must be on, and the user must allow it.
    if (!await Geolocator.isLocationServiceEnabled()) return false;
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied || permission == LocationPermission.deniedForever) {
      return false;
    }

    // 2. Get the notifications ready (once).
    await _initNotifications();

    // 3. Check the distance every time the user moves 100 meters.
    _subscription = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(accuracy: LocationAccuracy.high, distanceFilter: 100),
    ).listen(_check, onError: (_) {});
    return true;
  }

  @override
  void stop() {
    _subscription?.cancel();
    _subscription = null;
  }

  void _check(Position position) {
    for (final place in _places) {
      if (_announced.contains(place.id)) continue;
      final meters = Geolocator.distanceBetween(
        position.latitude,
        position.longitude,
        place.latitude,
        place.longitude,
      );
      if (meters <= nearbyMeters) {
        _announced.add(place.id);
        _show(place, meters);
      }
    }
  }

  Future<void> _initNotifications() async {
    if (_notificationsReady) return;
    await _notifications.initialize(
      const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: DarwinInitializationSettings(),
      ),
    );
    // Android 13+ asks the user before showing notifications.
    await _notifications
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
    _notificationsReady = true;
  }

  Future<void> _show(Place place, double meters) {
    final distance = meters < 100 ? 'right here' : '${(meters / 100).round() * 100} m away';
    return _notifications.show(
      place.id.hashCode,
      "You're near ${place.name}",
      '${place.city} · $distance. Open Tour Guide to see it.',
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'nearby_places',
          'Nearby places',
          channelDescription: 'Tells you when you are close to a tourist place',
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(),
      ),
    );
  }
}
