import 'package:cloud_firestore/cloud_firestore.dart';

import 'place.dart';
import 'places_repository.dart';

/// Reads places from the Firestore collection "places".
/// Each document is one Place (see Place.toJson); its id is the place id.
/// To add a place or a city, add a document here: no app update needed.
class FirestorePlacesRepository implements PlacesRepository {
  FirestorePlacesRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  @override
  Future<List<Place>> getPlaces(String countryId) async {
    final snapshot =
        await _firestore.collection('places').where('countryId', isEqualTo: countryId).get();
    final places = <Place>[];
    for (final doc in snapshot.docs) {
      // The document id is the place id, so a document without an "id" field
      // still works, and a broken one is skipped instead of failing the list.
      try {
        places.add(Place.fromJson({...doc.data(), 'id': doc.id}));
      } catch (_) {
        // Skip this document and keep the rest.
      }
    }
    return places;
  }
}
