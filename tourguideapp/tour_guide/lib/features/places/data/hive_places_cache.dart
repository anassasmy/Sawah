import 'dart:convert';

import 'package:hive/hive.dart';

import 'place.dart';
import 'world_places_repository.dart';

/// Saves places loaded from Wikidata on the phone with Hive (Flutter Advanced - Session 5),
/// one JSON string per country, so they open fast and work offline next time.
class HivePlacesCache implements PlacesCache {
  HivePlacesCache(this._box);

  /// Opened in firebase_setup.dart: Hive.openBox<String>('places_cache').
  final Box<String> _box;

  @override
  Future<List<Place>?> read(String countryId) async {
    final json = _box.get(countryId);
    if (json == null) return null;
    try {
      final items = jsonDecode(json) as List;
      return [
        for (final item in items)
          if (item is Map) Place.fromJson(Map<String, dynamic>.from(item)),
      ];
    } catch (_) {
      // A cache saved by an older version: ignore it and load fresh.
      return null;
    }
  }

  @override
  Future<void> write(String countryId, List<Place> places) =>
      _box.put(countryId, jsonEncode([for (final place in places) place.toJson()]));
}
