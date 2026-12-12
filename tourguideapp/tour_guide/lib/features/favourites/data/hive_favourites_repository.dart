import 'dart:convert';

import 'package:hive/hive.dart';

import '../../places/data/place.dart';
import 'favourites_repository.dart';

/// Saves Favourites on the phone with Hive, so they stay after closing the app.
/// Box "favourites": key = "user id|place id", value = JSON string {savedAt, place}.
/// Each account only sees its own Favourites.
class HiveFavouritesRepository implements FavouritesRepository {
  HiveFavouritesRepository(this._box, {required this.userId});

  static const String boxName = 'favourites';

  final Box<String> _box;

  /// The logged-in user's id (Firebase uid).
  final String Function() userId;

  String _key(String placeId) => '${userId()}|$placeId';

  @override
  Future<List<Place>> getAll() async {
    final prefix = '${userId()}|';
    final saved = _box.keys
        .where((key) => key.toString().startsWith(prefix))
        .map((key) => jsonDecode(_box.get(key)!) as Map<String, dynamic>)
        .toList()
      // Newest first.
      ..sort((a, b) => (b['savedAt'] as int).compareTo(a['savedAt'] as int));
    return [for (final item in saved) Place.fromJson(item['place'] as Map<String, dynamic>)];
  }

  @override
  Future<void> add(Place place) => _box.put(
        _key(place.id),
        jsonEncode({'savedAt': DateTime.now().millisecondsSinceEpoch, 'place': place.toJson()}),
      );

  @override
  Future<void> remove(String placeId) => _box.delete(_key(placeId));
}
