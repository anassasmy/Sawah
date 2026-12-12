import 'package:cloud_firestore/cloud_firestore.dart';

import 'hotel.dart';

/// Reads hotels from the Firestore collection "hotels" (see Hotel.toJson).
class FirestoreHotelsRepository implements HotelsRepository {
  FirestoreHotelsRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  @override
  Future<List<Hotel>> getHotels(String countryId) async {
    final snapshot =
        await _firestore.collection('hotels').where('countryId', isEqualTo: countryId).get();
    final hotels = <Hotel>[];
    for (final doc in snapshot.docs) {
      // The document id is the hotel id; a broken document is skipped.
      try {
        hotels.add(Hotel.fromJson({...doc.data(), 'id': doc.id}));
      } catch (_) {
        // Skip this document and keep the rest.
      }
    }
    hotels.sort((a, b) => b.rating.compareTo(a.rating));
    return hotels;
  }
}
