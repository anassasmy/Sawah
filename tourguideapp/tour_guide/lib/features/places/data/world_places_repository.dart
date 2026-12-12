import 'place.dart';
import 'places_repository.dart';
import 'wikidata_places_repository.dart';

/// Keeps places a country already loaded from Wikidata, so it opens fast next time.
/// [HivePlacesCache] keeps them on the phone; [MemoryPlacesCache] only while the app is open.
abstract class PlacesCache {
  Future<List<Place>?> read(String countryId);

  Future<void> write(String countryId, List<Place> places);
}

class MemoryPlacesCache implements PlacesCache {
  final Map<String, List<Place>> _places = {};

  @override
  Future<List<Place>?> read(String countryId) async => _places[countryId];

  @override
  Future<void> write(String countryId, List<Place> places) async => _places[countryId] = places;
}

/// Places for any country in the world:
/// 1. From the main source (Firestore, or the sample places when testing).
/// 2. If that fails or has none for this country: from the cache, so it works offline.
/// 3. If the cache has none either: live from Wikidata, then saved in the cache.
class WorldPlacesRepository implements PlacesRepository {
  WorldPlacesRepository({
    required PlacesRepository main,
    PlacesRepository? wikidata,
    PlacesCache? cache,
  })  : _main = main,
        _wikidata = wikidata ?? WikidataPlacesRepository(),
        _cache = cache ?? MemoryPlacesCache();

  final PlacesRepository _main;
  final PlacesRepository _wikidata;
  final PlacesCache _cache;

  @override
  Future<List<Place>> getPlaces(String countryId) async {
    // Offline: Firestore throws instead of returning an empty list, so the
    // cache has to be read on an error too, not only when there are no rows.
    try {
      final places = await _main.getPlaces(countryId);
      if (places.isNotEmpty) {
        await _writeCache(countryId, places);
        return places;
      }
    } catch (_) {
      // Fall through to the cache below.
    }

    final cached = await _cache.read(countryId);
    if (cached != null && cached.isNotEmpty) return cached;

    final live = await _wikidata.getPlaces(countryId);
    if (live.isNotEmpty) await _writeCache(countryId, live);
    return live;
  }

  Future<void> _writeCache(String countryId, List<Place> places) async {
    try {
      await _cache.write(countryId, places);
    } catch (_) {
      // A cache write is never worth failing the screen for.
    }
  }
}
