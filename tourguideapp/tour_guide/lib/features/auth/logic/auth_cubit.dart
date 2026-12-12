import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/auth_repository.dart';
import 'auth_state.dart';

/// Handles login, sign up and logout (Flutter Advanced - Session 3: Cubit).
class AuthCubit extends Cubit<AuthState> {
  AuthCubit(this._repository) : super(const AuthInitial());

  final AuthRepository _repository;

  AppUser? get currentUser => _repository.currentUser;

  bool get isLoggedIn => currentUser != null;

  Future<void> login(String email, String password) async {
    emit(const AuthLoading());
    try {
      final user = await _repository.login(email: email.trim(), password: password);
      emit(AuthAuthenticated(user));
    } on AuthException catch (e) {
      emit(AuthFailure(e.message));
    } catch (_) {
      // Anything that is not an AuthException (no Play Services, a platform
      // error, a plugin missing) must still end the spinner with a message.
      emit(const AuthFailure('Could not log you in. Please try again.'));
    }
  }

  Future<void> signUp(String email, String password) async {
    emit(const AuthLoading());
    try {
      final user = await _repository.signUp(email: email.trim(), password: password);
      emit(AuthAuthenticated(user));
    } on AuthException catch (e) {
      emit(AuthFailure(e.message));
    } catch (_) {
      emit(const AuthFailure('Could not create your account. Please try again.'));
    }
  }

  Future<void> logout() async {
    try {
      await _repository.logout();
    } catch (_) {
      // Logging out locally is what matters; a failed call still leaves the
      // user on the login screen below.
    }
    emit(const AuthInitial());
  }
}
