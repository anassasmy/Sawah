import '../../places/data/place.dart';

/// Saves the places the user wants to visit.
/// [HiveFavouritesRepository] is the real one; [MockFavouritesRepository] is for testing.
abstract class FavouritesRepository {
  Future<List<Place>> getAll();

  Future<void> add(Place place);

  Future<void> remove(String placeId);
}

/// Test repository that keeps the list in memory.
class MockFavouritesRepository implements FavouritesRepository {
  final List<Place> _items = [];

  @override
  Future<List<Place>> getAll() async => List.unmodifiable(_items);

  @override
  Future<void> add(Place place) async {
    if (_items.every((p) => p.id != place.id)) _items.insert(0, place);
  }

  @override
  Future<void> remove(String placeId) async => _items.removeWhere((p) => p.id == placeId);
}
