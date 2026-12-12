import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'review.dart';

/// Reads and saves reviews in the Firestore collection "reviews".
/// Every user sees everyone's reviews.
class FirestoreFeedbackRepository implements FeedbackRepository {
  FirestoreFeedbackRepository({FirebaseFirestore? firestore, FirebaseAuth? auth})
      : _firestore = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  /// Newest 50 reviews of one place. A limit keeps the read small and cheap
  /// however popular a place gets.
  static const int maxReviews = 50;

  CollectionReference<Map<String, dynamic>> get _reviews => _firestore.collection('reviews');

  @override
  Future<List<Review>> getReviews(String placeId) async {
    final snapshot = await _reviews
        .where('placeId', isEqualTo: placeId)
        .limit(maxReviews)
        .get();
    final reviews = <Review>[];
    for (final doc in snapshot.docs) {
      // The document id is not used: placeId lives in the document itself.
      try {
        reviews.add(Review.fromJson({...doc.data(), 'placeId': doc.data()['placeId'] ?? placeId}));
      } catch (_) {
        // Skip a broken review and keep the rest.
      }
    }
    // Sorted here (newest first) so Firestore doesn't need an extra index.
    reviews.sort((a, b) => b.date.compareTo(a.date));
    return reviews;
  }

  @override
  Future<void> addReview(Review review) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw StateError('You have to be logged in to write a review.');
    }
    await _reviews.add({
      ...review.toJson(),
      // Who wrote it. The security rules check this matches the logged-in user.
      'userId': user.uid,
    });
  }
}
