import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/company.dart';

sealed class CompaniesState {
  const CompaniesState();
}

class CompaniesLoading extends CompaniesState {
  const CompaniesLoading();
}

class CompaniesLoaded extends CompaniesState {
  const CompaniesLoaded(this.companies);

  final List<Company> companies;
}

class CompaniesError extends CompaniesState {
  const CompaniesError(this.message);

  final String message;
}

/// Loads the trip companies (Flutter Advanced - Session 3: Cubit).
class CompaniesCubit extends Cubit<CompaniesState> {
  CompaniesCubit(this._repository) : super(const CompaniesLoading());

  final CompaniesRepository _repository;

  Future<void> load(String countryId) async {
    emit(const CompaniesLoading());
    try {
      emit(CompaniesLoaded(await _repository.getCompanies(countryId)));
    } catch (_) {
      emit(const CompaniesError('Could not load companies. Please try again.'));
    }
  }
}
