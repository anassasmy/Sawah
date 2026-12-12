import '../../features/places/data/place.dart';

/// Watches the user's location and sends a notification when they are near a place.
/// [GeoProximityService] is the real one (geolocator + local notifications).
abstract class ProximityService {
  /// Places to watch, e.g. all the places in the chosen country.
  void setPlaces(List<Place> places);

  /// Asks for location permission and starts watching.
  /// Returns false if the user refused or location is off.
  Future<bool> start();

  void stop();
}

/// Test version: does nothing, but says yes so the switch works in DartPad.
class MockProximityService implements ProximityService {
  @override
  void setPlaces(List<Place> places) {}

  @override
  Future<bool> start() async => true;

  @override
  void stop() {}
}
