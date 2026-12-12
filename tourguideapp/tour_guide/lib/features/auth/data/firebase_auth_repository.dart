import 'package:firebase_auth/firebase_auth.dart';

import 'auth_repository.dart';

/// Login, sign up and logout with Firebase Authentication (email and password).
/// Firebase remembers the user, so they stay logged in after closing the app.
class FirebaseAuthRepository implements AuthRepository {
  FirebaseAuthRepository({FirebaseAuth? auth}) : _auth = auth ?? FirebaseAuth.instance;

  final FirebaseAuth _auth;

  @override
  AppUser? get currentUser {
    final user = _auth.currentUser;
    if (user == null) return null;
    return AppUser(email: user.email ?? '', uid: user.uid);
  }

  @override
  Future<AppUser> login({required String email, required String password}) async {
    try {
      await _auth.signInWithEmailAndPassword(email: email, password: password);
      return currentUser!;
    } on FirebaseAuthException catch (e) {
      throw AuthException(_message(e.code));
    }
  }

  @override
  Future<AppUser> signUp({required String email, required String password}) async {
    try {
      await _auth.createUserWithEmailAndPassword(email: email, password: password);
      return currentUser!;
    } on FirebaseAuthException catch (e) {
      throw AuthException(_message(e.code));
    }
  }

  @override
  Future<void> logout() => _auth.signOut();

  /// Turns Firebase error codes into short messages for the user.
  String _message(String code) {
    switch (code) {
      case 'invalid-credential':
      case 'wrong-password':
      case 'user-not-found':
        return 'Incorrect email or password.';
      case 'email-already-in-use':
        return 'An account with this email already exists.';
      case 'weak-password':
        return 'Password must be at least 6 characters.';
      case 'invalid-email':
        return 'Please enter a valid email.';
      case 'too-many-requests':
        return 'Too many tries. Please wait a moment and try again.';
      case 'network-request-failed':
        return 'No internet connection. Please try again.';
      default:
        return 'Something went wrong. Please try again.';
    }
  }
}
