import 'package:cloud_firestore/cloud_firestore.dart';

import '../../features/companies/data/company.dart';
import '../../features/feedback/data/review.dart';
import '../../features/hotels/data/hotel.dart';
import '../../features/places/data/places_repository.dart';
import '../../features/places/data/wikidata_places_repository.dart';
import '../services/sample_data_uploader.dart';

/// Uploads the sample places, companies, hotels and reviews to Firestore so a
/// new Firebase project has content. It also loads the places of [popularCountryIds]
/// from Wikidata once and saves them in Firestore, so those countries open fast.
/// (Other countries still work: the app loads them live from Wikidata.) Places, companies and hotels use their id as the document id, so running it
/// twice updates them instead of making copies. Reviews are only added once.
class FirestoreSeeder implements SampleDataUploader {
  FirestoreSeeder({FirebaseFirestore? firestore, PlacesRepository? wikidata})
      : _firestore = firestore ?? FirebaseFirestore.instance,
        _wikidata = wikidata ?? WikidataPlacesRepository();

  final FirebaseFirestore _firestore;
  final PlacesRepository _wikidata;

  /// Countries (besides the 4 with hand-written places) saved in Firestore from Wikidata.
  static const List<String> popularCountryIds = [
    'it', 'es', 'gr', 'pt', 'gb', 'de', 'nl', 'ch', 'at', 'hr', // Europe
    'ma', 'tn', 'ae', 'jo', 'lb', 'om', 'qa', // Middle East and North Africa
    'jp', 'cn', 'kr', 'th', 'id', 'my', 'vn', 'in', // Asia
    'us', 'mx', 'br', 'pe', 'au', // Americas and Australia
  ];

  @override
  Future<int> upload() async {
    final batch = _firestore.batch();
    var count = 0;

    for (final place in MockPlacesRepository.samples) {
      batch.set(_firestore.collection('places').doc(place.id), place.toJson());
      count++;
    }
    for (final company in MockCompaniesRepository.samples) {
      batch.set(_firestore.collection('companies').doc(company.id), company.toJson());
      count++;
    }
    for (final hotel in MockHotelsRepository.samples) {
      batch.set(_firestore.collection('hotels').doc(hotel.id), hotel.toJson());
      count++;
    }

    final hasReviews = (await _firestore.collection('reviews').limit(1).get()).docs.isNotEmpty;
    if (!hasReviews) {
      for (final review in MockFeedbackRepository.samples) {
        batch.set(_firestore.collection('reviews').doc(), {...review.toJson(), 'userId': 'sample'});
        count++;
      }
    }

    await batch.commit();

    // One batch per country (a batch holds at most 500 writes).
    for (final countryId in popularCountryIds) {
      try {
        final places = await _wikidata.getPlaces(countryId);
        final countryBatch = _firestore.batch();
        for (final place in places) {
          countryBatch.set(_firestore.collection('places').doc(place.id), place.toJson());
        }
        await countryBatch.commit();
        count += places.length;
      } catch (_) {
        // Skip a country Wikidata didn't answer for; the app still loads it live.
      }
    }
    return count;
  }
}
