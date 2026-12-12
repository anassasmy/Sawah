import 'package:flutter_bloc/flutter_bloc.dart';

import '../../places/data/place.dart';
import '../../places/data/places_repository.dart';

/// What the Search screen shows.
class SearchState {
  const SearchState({
    this.loading = true,
    this.all = const [],
    this.query = '',
    this.interests = const {},
    this.freeOnly = false,
    this.error,
  });

  final bool loading;

  /// Every place in the country (the search runs on this list).
  final List<Place> all;

  final String query;

  /// Selected interest ids. Empty = all interests.
  final Set<String> interests;

  final bool freeOnly;

  /// Set when the places could not be loaded. Shown instead of "No places found",
  /// which used to make a network failure look like an empty country.
  final String? error;

  bool get hasFilters => interests.isNotEmpty || freeOnly;

  /// Places that match the text and every filter.
  List<Place> get results {
    final text = query.trim().toLowerCase();
    return all.where((place) {
      final matchesText = text.isEmpty ||
          place.name.toLowerCase().contains(text) ||
          place.city.toLowerCase().contains(text) ||
          place.description.toLowerCase().contains(text);
      final matchesInterest = interests.isEmpty || place.interests.any(interests.contains);
      final matchesFree = !freeOnly || place.ticketPrice == 0;
      return matchesText && matchesInterest && matchesFree;
    }).toList();
  }

  SearchState copyWith({
    bool? loading,
    List<Place>? all,
    String? query,
    Set<String>? interests,
    bool? freeOnly,
    String? error,
    bool clearError = false,
  }) {
    return SearchState(
      loading: loading ?? this.loading,
      all: all ?? this.all,
      query: query ?? this.query,
      interests: interests ?? this.interests,
      freeOnly: freeOnly ?? this.freeOnly,
      error: clearError ? null : (error ?? this.error),
    );
  }
}

/// Search and filter the places of a country (Flutter Advanced - Session 3: Cubit).
/// Made fresh each time the Search screen opens.
class SearchCubit extends Cubit<SearchState> {
  SearchCubit(this._repository) : super(const SearchState());

  final PlacesRepository _repository;

  Future<void> load(String countryId) async {
    emit(state.copyWith(loading: true, clearError: true));
    try {
      emit(state.copyWith(loading: false, all: await _repository.getPlaces(countryId)));
    } catch (_) {
      emit(state.copyWith(
        loading: false,
        all: const [],
        error: 'Could not load places. Check your connection and try again.',
      ));
    }
  }

  void setQuery(String query) => emit(state.copyWith(query: query));

  void toggleInterest(String id) {
    final updated = {...state.interests};
    updated.contains(id) ? updated.remove(id) : updated.add(id);
    emit(state.copyWith(interests: updated));
  }

  void toggleFreeOnly() => emit(state.copyWith(freeOnly: !state.freeOnly));

  void clearFilters() => emit(state.copyWith(interests: const {}, freeOnly: false));
}
