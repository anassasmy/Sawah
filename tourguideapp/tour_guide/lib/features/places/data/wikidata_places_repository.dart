import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../../countries/data/country.dart';
import 'place.dart';
import 'places_repository.dart';

/// Loads the best-known tourist places of any country from Wikidata, with Dio
/// (Flutter Advanced - Session 4: Dio). Free, no key, no account.
///
/// 1. Search: places in the country that have a photo and a location and are a
///    temple, castle, museum, national park... (Wikidata ranks famous ones first).
/// 2. Details: name, short description, location, photo and type of each place.
/// 3. Cities: the name of the city each place is in.
class WikidataPlacesRepository implements PlacesRepository {
  WikidataPlacesRepository({Dio? dio, this.maxPlaces = 15})
      : _dio = dio ??
            Dio(BaseOptions(
              baseUrl: 'https://www.wikidata.org/',
              connectTimeout: const Duration(seconds: 15),
              receiveTimeout: const Duration(seconds: 20),
              // Wikidata asks apps to say who they are (browsers don't allow this header).
              headers: kIsWeb ? null : {'User-Agent': 'TourGuideApp/1.0 (Flutter student project)'},
            ));

  final Dio _dio;
  final int maxPlaces;

  /// Wikidata "types" we look for, and the app interest each one matches.
  static const Map<String, String> _types = {
    'Q570116': 'family', // tourist attraction
    'Q839954': 'history', // archaeological site
    'Q23413': 'history', // castle
    'Q16560': 'history', // palace
    'Q44539': 'history', // temple
    'Q5393308': 'history', // Buddhist temple
    'Q845945': 'history', // Shinto shrine
    'Q32815': 'history', // mosque
    'Q2977': 'history', // cathedral
    'Q4989906': 'history', // monument
    'Q9259': 'history', // World Heritage Site
    'Q1081138': 'history', // historic site
    'Q12518': 'history', // tower
    'Q33506': 'art', // museum
    'Q46169': 'adventure', // national park
    'Q179049': 'adventure', // nature reserve
    'Q40080': 'wellness', // beach
  };

  /// About how long a visit takes for some types, in hours (others: 2).
  static const Map<String, double> _visitHours = {
    'Q46169': 4,
    'Q179049': 3,
    'Q40080': 3,
    'Q839954': 2.5,
    'Q33506': 2.5,
    'Q4989906': 1,
    'Q12518': 1,
  };

  @override
  Future<List<Place>> getPlaces(String countryId) async {
    final country = countryById(countryId);

    // 1. Search
    final search = await _dio.get<Map<String, dynamic>>('w/api.php', queryParameters: {
      'action': 'query',
      'list': 'search',
      'format': 'json',
      'origin': '*',
      'srlimit': 40,
      'srsearch': 'haswbstatement:P17=${country.wikidataId} haswbstatement:P18 haswbstatement:P625 '
          'haswbstatement:${_types.keys.map((t) => 'P31=$t').join('|')}',
    });
    final ids = [
      for (final hit in (search.data!['query']['search'] as List)) hit['title'] as String,
    ];
    if (ids.isEmpty) return [];

    // 2. Details
    final entities = await _entities(ids, props: 'labels|descriptions|claims');

    final places = <Place>[];
    final cityIds = <String, String>{}; // place id -> city entity id
    final photos = <String, String>{}; // place id -> photo file name on Wikimedia Commons
    final perType = <String, int>{};
    for (final id in ids) {
      final item = entities[id] as Map<String, dynamic>?;
      if (item == null) continue;
      final name = item['labels']?['en']?['value'] as String?;
      final location = _claimValue(item, 'P625') as Map<String, dynamic>?;
      final photo = _claimValue(item, 'P18') as String?;
      if (name == null || location == null || photo == null) continue;

      final types = _claimIds(item, 'P31').where(_types.containsKey).toList();
      final mainType = types.isEmpty ? 'Q570116' : types.first;
      // At most 4 of the same type, so the list isn't only temples or only museums.
      if ((perType[mainType] ?? 0) >= 4) continue;
      perType[mainType] = (perType[mainType] ?? 0) + 1;

      final description = item['descriptions']?['en']?['value'] as String? ?? 'Tourist place in ${country.name}';
      final cityId = _claimIds(item, 'P131').firstOrNull;
      final placeId = 'wd-${id.toLowerCase()}';
      if (cityId != null) cityIds[placeId] = cityId;
      photos[placeId] = photo;

      places.add(Place(
        id: placeId,
        countryId: countryId,
        name: name,
        city: country.name,
        description: '${description[0].toUpperCase()}${description.substring(1)}.',
        interests: {for (final t in types) _types[t]!}.toList(),
        image: _filePath(photo),
        latitude: (location['latitude'] as num).toDouble(),
        longitude: (location['longitude'] as num).toDouble(),
        visitHours: _visitHours[mainType] ?? 2,
        // ticketPrice stays null: Wikidata has no prices, the app shows "Price on site".
      ));
      if (places.length == maxPlaces) break;
    }

    // 3. City names and photo links
    final cities = await _cityNames(cityIds.values.toSet().toList());
    final thumbnails = await _thumbnails(photos.values.toSet().toList());
    return [
      for (final place in places)
        place.copyWith(city: cities[cityIds[place.id]], image: thumbnails[photos[place.id]]),
    ];
  }

  /// A link that always opens the photo (used if the thumbnail call fails).
  static String _filePath(String file) =>
      'https://commons.wikimedia.org/wiki/Special:FilePath/${Uri.encodeComponent(file)}?width=900';

  /// Direct links to 900px versions of the photos, from the Wikimedia Commons API.
  Future<Map<String, String>> _thumbnails(List<String> files) async {
    if (files.isEmpty) return {};
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        'https://commons.wikimedia.org/w/api.php',
        queryParameters: {
          'action': 'query',
          'format': 'json',
          'origin': '*',
          'prop': 'imageinfo',
          'iiprop': 'url',
          'iiurlwidth': 900,
          'titles': files.take(50).map((f) => 'File:$f').join('|'),
        },
      );
      final query = response.data!['query'] as Map<String, dynamic>;
      // The API changes "a_b.jpg" to "File:A b.jpg": map its names back to ours.
      final names = {for (final f in files) 'File:$f': f};
      for (final n in (query['normalized'] as List? ?? [])) {
        names[n['to'] as String] = names[n['from'] as String] ?? n['from'] as String;
      }
      final result = <String, String>{};
      for (final page in (query['pages'] as Map<String, dynamic>).values) {
        final url = (page['imageinfo'] as List?)?.first['thumburl'] as String?;
        final file = names[page['title']];
        if (url != null && file != null) result[file] = url;
      }
      return result;
    } catch (_) {
      return {};
    }
  }

  Future<Map<String, dynamic>> _entities(List<String> ids, {required String props}) async {
    final response = await _dio.get<Map<String, dynamic>>('w/api.php', queryParameters: {
      'action': 'wbgetentities',
      'format': 'json',
      'origin': '*',
      'languages': 'en',
      'props': props,
      'ids': ids.take(50).join('|'),
    });
    return response.data!['entities'] as Map<String, dynamic>;
  }

  Future<Map<String, String>> _cityNames(List<String> ids) async {
    if (ids.isEmpty) return {};
    try {
      final entities = await _entities(ids, props: 'labels');
      return {
        for (final id in ids)
          if (entities[id]?['labels']?['en']?['value'] != null) id: entities[id]['labels']['en']['value'] as String,
      };
    } catch (_) {
      return {}; // The city names are nice to have; the places still show without them.
    }
  }

  /// The value of the first statement of [property], e.g. P18 -> the photo's file name.
  static Object? _claimValue(Map<String, dynamic> item, String property) {
    final claims = item['claims']?[property] as List?;
    if (claims == null || claims.isEmpty) return null;
    return claims.first['mainsnak']?['datavalue']?['value'];
  }

  /// The ids an item-valued property points to, e.g. P31 -> ["Q44539", ...].
  static List<String> _claimIds(Map<String, dynamic> item, String property) {
    final claims = item['claims']?[property] as List? ?? [];
    return [
      for (final claim in claims)
        if (claim['mainsnak']?['datavalue']?['value']?['id'] != null)
          claim['mainsnak']['datavalue']['value']['id'] as String,
    ];
  }
}
