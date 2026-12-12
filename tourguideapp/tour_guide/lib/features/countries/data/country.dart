import 'world_countries.dart';

/// A country the user can plan a trip to.
class Country {
  const Country({
    required this.id,
    required this.wikidataId,
    required this.iso2,
    required this.name,
    required this.currency,
    required this.minLat,
    required this.maxLat,
    required this.minLng,
    required this.maxLng,
    this.image = '',
  });

  final String id;

  /// The country's id on Wikidata (e.g. "Q79" for Egypt), used to load its places.
  final String wikidataId;

  /// Two-letter country code, e.g. "EG".
  final String iso2;

  final String name;

  /// Cover photo for the country card ('' = no photo, the flag is shown instead).
  final String image;

  /// Currency code used for trip prices, e.g. "EGP".
  final String currency;

  // Rough borders of the country, used to place the map when there are no places yet.
  final double minLat, maxLat, minLng, maxLng;

  /// The flag emoji, built from the country code (each letter -> a "regional indicator" symbol).
  String get flag => String.fromCharCodes(iso2.toUpperCase().codeUnits.map((c) => 0x1F1E6 + c - 65));

  Country copyWith({String? image}) => Country(
        id: id,
        wikidataId: wikidataId,
        iso2: iso2,
        name: name,
        currency: currency,
        minLat: minLat,
        maxLat: maxLat,
        minLng: minLng,
        maxLng: maxLng,
        image: image ?? this.image,
      );
}

String _photo(int id) =>
    'https://images.pexels.com/photos/$id/pexels-photo-$id.jpeg?auto=compress&cs=tinysrgb&w=900';

/// Cover photos for the countries shown as big cards on the Country screen.
final Map<String, String> _featuredPhotos = {
  'egypt': _photo(15127201),
  'turkey': _photo(9896355),
  'france': _photo(30379456),
  'saudi': _photo(11118464),
};

/// The countries shown as big photo cards first.
final List<Country> kFeaturedCountries = [
  for (final entry in _featuredPhotos.entries)
    kWorldCountries.firstWhere((c) => c.id == entry.key).copyWith(image: entry.value),
];

/// All countries in the app (featured ones keep their photo), sorted by name.
final List<Country> kCountries = [
  for (final country in kWorldCountries)
    kFeaturedCountries.firstWhere((f) => f.id == country.id, orElse: () => country),
];

Country countryById(String id) =>
    kCountries.firstWhere((c) => c.id == id, orElse: () => kFeaturedCountries.first);

/// Saves which country the user picked.
/// [PrefsCountryRepository] is the real one; [MockCountryRepository] is for testing.
abstract class CountryRepository {
  Future<String?> loadSelectedId();

  Future<void> saveSelectedId(String id);
}

/// Test repository that keeps the choice in memory.
class MockCountryRepository implements CountryRepository {
  String? _selectedId;

  @override
  Future<String?> loadSelectedId() async => _selectedId;

  @override
  Future<void> saveSelectedId(String id) async => _selectedId = id;
}
