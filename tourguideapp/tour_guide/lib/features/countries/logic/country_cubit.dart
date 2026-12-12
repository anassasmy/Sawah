import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/country.dart';

/// The country the user is planning a trip to (null until they pick one).
class CountryCubit extends Cubit<Country?> {
  CountryCubit(this._repository) : super(null);

  final CountryRepository _repository;

  Future<void> load() async {
    final id = await _repository.loadSelectedId();
    emit(id == null ? null : countryById(id));
  }

  Future<void> select(Country country) async {
    emit(country);
    await _repository.saveSelectedId(country.id);
  }
}
