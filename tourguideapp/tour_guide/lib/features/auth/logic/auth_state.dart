import '../data/auth_repository.dart';

/// The states the auth screen can be in.
sealed class AuthState {
  const AuthState();
}

class AuthInitial extends AuthState {
  const AuthInitial();
}

class AuthLoading extends AuthState {
  const AuthLoading();
}

class AuthAuthenticated extends AuthState {
  const AuthAuthenticated(this.user);

  final AppUser user;
}

class AuthFailure extends AuthState {
  const AuthFailure(this.message);

  final String message;
}
