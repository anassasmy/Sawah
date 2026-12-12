import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/review.dart';

/// Reviews of the places the user opened, by place id, plus what went wrong.
/// Each place keeps its own loading flag and error message, so a failure on one
/// place does not blank the others.
class FeedbackState {
  const FeedbackState({
    this.reviews = const {},
    this.errors = const {},
    this.loading = const {},
  });

  final Map<String, List<Review>> reviews;
  final Map<String, String> errors;
  final Set<String> loading;

  /// null while the reviews of [placeId] have not arrived yet.
  List<Review>? reviewsOf(String placeId) => reviews[placeId];

  String? errorOf(String placeId) => errors[placeId];

  bool isLoading(String placeId) => loading.contains(placeId);
}

/// Reviews of the places the user opened (Flutter Advanced - Session 3: Cubit).
class FeedbackCubit extends Cubit<FeedbackState> {
  FeedbackCubit(this._repository) : super(const FeedbackState());

  final FeedbackRepository _repository;

  List<Review>? reviewsOf(String placeId) => state.reviewsOf(placeId);

  String? errorOf(String placeId) => state.errorOf(placeId);

  Future<void> load(String placeId) async {
    emit(FeedbackState(
      reviews: state.reviews,
      errors: {...state.errors}..remove(placeId),
      loading: {...state.loading, placeId},
    ));
    try {
      final reviews = await _repository.getReviews(placeId);
      emit(FeedbackState(
        reviews: {...state.reviews, placeId: reviews},
        errors: {...state.errors}..remove(placeId),
        loading: {...state.loading}..remove(placeId),
      ));
    } catch (_) {
      // Offline, or the rules refused the read: say so instead of spinning.
      emit(FeedbackState(
        reviews: state.reviews,
        errors: {
          ...state.errors,
          placeId: 'Could not load reviews. Check your connection and try again.',
        },
        loading: {...state.loading}..remove(placeId),
      ));
    }
  }

  /// Returns false when the review could not be saved.
  Future<bool> add(Review review) async {
    try {
      await _repository.addReview(review);
    } catch (_) {
      emit(FeedbackState(
        reviews: state.reviews,
        errors: {
          ...state.errors,
          review.placeId: 'Could not save your review. Check your connection and try again.',
        },
        loading: state.loading,
      ));
      return false;
    }
    await load(review.placeId);
    return true;
  }
}

/// Average stars of a list of reviews, e.g. 4.5. Returns 0 for no reviews.
double averageStars(List<Review> reviews) {
  if (reviews.isEmpty) return 0;
  return reviews.fold(0, (sum, r) => sum + r.stars) / reviews.length;
}
