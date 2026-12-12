import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/hotel.dart';

sealed class HotelsState {
  const HotelsState();
}

class HotelsLoading extends HotelsState {
  const HotelsLoading();
}

class HotelsLoaded extends HotelsState {
  const HotelsLoaded(this.hotels);

  final List<Hotel> hotels;
}

class HotelsError extends HotelsState {
  const HotelsError(this.message);

  final String message;
}

/// Loads the hotels in the selected country (Flutter Advanced - Session 3: Cubit).
class HotelsCubit extends Cubit<HotelsState> {
  HotelsCubit(this._repository) : super(const HotelsLoading());

  final HotelsRepository _repository;

  Future<void> load(String countryId) async {
    emit(const HotelsLoading());
    try {
      emit(HotelsLoaded(await _repository.getHotels(countryId)));
    } catch (_) {
      emit(const HotelsError('Could not load hotels. Please try again.'));
    }
  }
}
