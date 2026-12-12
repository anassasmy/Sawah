import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/interests_repository.dart';

/// Holds the ids of the interests the user picked (Flutter Advanced - Session 3: Cubit).
class InterestsCubit extends Cubit<Set<String>> {
  InterestsCubit(this._repository) : super(const {});

  final InterestsRepository _repository;

  bool get hasSelection => state.isNotEmpty;

  Future<void> load() async => emit(await _repository.load());

  void toggle(String id) {
    final updated = {...state};
    updated.contains(id) ? updated.remove(id) : updated.add(id);
    emit(updated);
  }

  Future<void> save() => _repository.save(state);
}
