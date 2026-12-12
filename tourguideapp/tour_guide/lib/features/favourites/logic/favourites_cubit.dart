import 'package:flutter_bloc/flutter_bloc.dart';

import '../../places/data/place.dart';
import '../data/favourites_repository.dart';

/// The places the user added to Favourites (Flutter Advanced - Session 3: Cubit).
class FavouritesCubit extends Cubit<List<Place>> {
  FavouritesCubit(this._repository) : super(const []);

  final FavouritesRepository _repository;

  bool contains(String placeId) => state.any((p) => p.id == placeId);

  Future<void> load() async => emit(await _repository.getAll());

  Future<void> add(Place place) async {
    await _repository.add(place);
    await load();
  }

  Future<void> remove(String placeId) async {
    await _repository.remove(placeId);
    await load();
  }

  /// Adds the place if it is not saved, removes it if it is.
  /// Returns true when the place is now saved.
  Future<bool> toggle(Place place) async {
    if (contains(place.id)) {
      await remove(place.id);
      return false;
    }
    await add(place);
    return true;
  }
}
