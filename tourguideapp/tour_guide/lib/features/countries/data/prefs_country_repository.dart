import 'package:shared_preferences/shared_preferences.dart';

import 'country.dart';

/// Remembers the chosen country on the phone with Shared Preferences (one per account).
class PrefsCountryRepository implements CountryRepository {
  PrefsCountryRepository(this._prefs, {required this.userId});

  final SharedPreferences _prefs;

  /// The logged-in user's id (Firebase uid).
  final String Function() userId;

  String get _key => 'selected_country_${userId()}';

  @override
  Future<String?> loadSelectedId() async => _prefs.getString(_key);

  @override
  Future<void> saveSelectedId(String id) => _prefs.setString(_key, id);
}
