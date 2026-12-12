import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/place.dart';
import '../data/places_repository.dart';

sealed class PlacesState {
  const PlacesState();
}

class PlacesLoading extends PlacesState {
  const PlacesLoading();
}

class PlacesLoaded extends PlacesState {
  const PlacesLoaded(this.places, {this.all = const []});

  /// The places that match the user's interests (or all of them if none match).
  final List<Place> places;

  /// Every place in the country, before the interest filter.
  /// The Plan tab uses this, so it does not query the same country twice.
  final List<Place> all;
}

class PlacesError extends PlacesState {
  const PlacesError(this.message);

  final String message;
}

/// Loads the places in the selected country that match the user's interests
/// (Flutter Advanced - Session 3: Cubit).
class PlacesCubit extends Cubit<PlacesState> {
  PlacesCubit(this._repository) : super(const PlacesLoading());

  final PlacesRepository _repository;

  /// The country the current state belongs to, so a screen can tell whether it
  /// has to load again or can reuse what is already in memory.
  String? countryId;

  Future<void> load({required String countryId, required Set<String> interests}) async {
    this.countryId = countryId;
    emit(const PlacesLoading());
    try {
      final all = await _repository.getPlaces(countryId);
      final matching =
          all.where((place) => place.interests.any(interests.contains)).toList();
      // If nothing matches, show everything instead of an empty screen.
      emit(PlacesLoaded(matching.isEmpty ? all : matching, all: all));
    } catch (_) {
      emit(const PlacesError('Could not load places. Check your connection and try again.'));
    }
  }
}
