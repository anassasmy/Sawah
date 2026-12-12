import '../../../core/utils/json_read.dart';

/// A user's feedback on a place: stars and a short comment.
class Review {
  const Review({
    required this.placeId,
    required this.author,
    required this.stars,
    required this.comment,
    required this.date,
  });

  final String placeId;
  final String author;

  /// 1 to 5.
  final int stars;

  final String comment;
  final DateTime date;

  /// Missing fields fall back to safe values, so one hand-written review in the
  /// console cannot break the whole list.
  factory Review.fromJson(Map<String, dynamic> json) => Review(
        placeId: JsonRead.text(json['placeId']),
        author: JsonRead.text(json['author'], fallback: 'Traveler'),
        stars: JsonRead.integer(json['stars'], fallback: 5).clamp(1, 5).toInt(),
        comment: JsonRead.text(json['comment']),
        date: DateTime.tryParse(JsonRead.text(json['date'])) ?? DateTime(2026),
      );

  Map<String, dynamic> toJson() => {
        'placeId': placeId,
        'author': author,
        'stars': stars,
        'comment': comment,
        'date': date.toIso8601String(),
      };
}

/// Where reviews are read from and saved to.
/// [FirestoreFeedbackRepository] is the real one; [MockFeedbackRepository] is for testing.
abstract class FeedbackRepository {
  Future<List<Review>> getReviews(String placeId);

  Future<void> addReview(Review review);
}

/// Test repository with a few sample reviews, kept in memory.
class MockFeedbackRepository implements FeedbackRepository {
  /// Sample reviews. Also uploaded to Firestore once by FirestoreSeeder.
  static final List<Review> samples = [
    Review(
      placeId: 'giza-pyramids',
      author: 'Mariam',
      stars: 5,
      comment: 'Go early in the morning, it is less crowded and not too hot.',
      date: DateTime(2026, 10, 2),
    ),
    Review(
      placeId: 'giza-pyramids',
      author: 'Omar',
      stars: 4,
      comment: 'Amazing place. Bring water and comfortable shoes.',
      date: DateTime(2026, 9, 14),
    ),
    Review(
      placeId: 'karnak',
      author: 'Salma',
      stars: 5,
      comment: 'The hall of columns is huge. The evening light show is worth it.',
      date: DateTime(2026, 8, 21),
    ),
    Review(
      placeId: 'khan-el-khalili',
      author: 'Youssef',
      stars: 4,
      comment: 'Great for souvenirs. Ask the price before you buy.',
      date: DateTime(2026, 11, 3),
    ),
    Review(
      placeId: 'hagia-sophia',
      author: 'Laila',
      stars: 5,
      comment: 'Beautiful inside. Check the visiting hours before you go.',
      date: DateTime(2026, 7, 30),
    ),
    Review(
      placeId: 'eiffel-tower',
      author: 'Karim',
      stars: 4,
      comment: 'Book the tickets online to skip the long line.',
      date: DateTime(2026, 6, 12),
    ),
  ];

  @override
  Future<List<Review>> getReviews(String placeId) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    final list = samples.where((r) => r.placeId == placeId).toList()
      ..sort((a, b) => b.date.compareTo(a.date));
    return list;
  }

  @override
  Future<void> addReview(Review review) async => samples.add(review);
}
