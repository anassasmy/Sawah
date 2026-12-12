import 'package:shared_preferences/shared_preferences.dart';

import 'interests_repository.dart';

/// Remembers the picked interests on the phone with Shared Preferences (one list per account).
class PrefsInterestsRepository implements InterestsRepository {
  PrefsInterestsRepository(this._prefs, {required this.userId});

  final SharedPreferences _prefs;

  /// The logged-in user's id (Firebase uid).
  final String Function() userId;

  String get _key => 'interests_${userId()}';

  @override
  Future<Set<String>> load() async => (_prefs.getStringList(_key) ?? const []).toSet();

  @override
  Future<void> save(Set<String> ids) => _prefs.setStringList(_key, ids.toList());
}
