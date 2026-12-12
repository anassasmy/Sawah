/// The logged-in user.
class AppUser {
  const AppUser({required this.email, this.uid = ''});

  final String email;

  /// Firebase user id. Empty in the mock version.
  final String uid;
}

/// Thrown when login or sign up fails. [message] is shown to the user.
class AuthException implements Exception {
  const AuthException(this.message);

  final String message;
}

/// What the screens need from authentication.
/// The screens only talk to this class: [FirebaseAuthRepository] is the real
/// one, [MockAuthRepository] is used for tests and DartPad.
abstract class AuthRepository {
  AppUser? get currentUser;

  Future<AppUser> login({required String email, required String password});

  Future<AppUser> signUp({required String email, required String password});

  Future<void> logout();
}

/// Test repository that keeps accounts in memory.
/// Demo account: demo@tourguide.com / 123456
class MockAuthRepository implements AuthRepository {
  final Map<String, String> _accounts = {'demo@tourguide.com': '123456'};
  AppUser? _currentUser;

  static const _fakeDelay = Duration(milliseconds: 900);

  @override
  AppUser? get currentUser => _currentUser;

  @override
  Future<AppUser> login({required String email, required String password}) async {
    await Future<void>.delayed(_fakeDelay);
    final key = email.toLowerCase();
    if (_accounts[key] != password) {
      throw const AuthException('Incorrect email or password.');
    }
    return _currentUser = AppUser(email: key);
  }

  @override
  Future<AppUser> signUp({required String email, required String password}) async {
    await Future<void>.delayed(_fakeDelay);
    final key = email.toLowerCase();
    if (_accounts.containsKey(key)) {
      throw const AuthException('An account with this email already exists.');
    }
    _accounts[key] = password;
    return _currentUser = AppUser(email: key);
  }

  @override
  Future<void> logout() async {
    _currentUser = null;
  }
}
