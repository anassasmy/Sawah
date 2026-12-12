import 'package:shared_preferences/shared_preferences.dart';

import 'settings_repository.dart';

/// Remembers Dark mode, Notifications and Nearby alerts on the phone with Shared Preferences.
class PrefsSettingsRepository implements SettingsRepository {
  PrefsSettingsRepository(this._prefs);

  static const String _darkModeKey = 'dark_mode';
  static const String _notificationsKey = 'notifications';
  static const String _nearbyKey = 'nearby_alerts';

  final SharedPreferences _prefs;

  @override
  Future<AppSettings> load() async => AppSettings(
        darkMode: _prefs.getBool(_darkModeKey) ?? false,
        notifications: _prefs.getBool(_notificationsKey) ?? true,
        nearbyAlerts: _prefs.getBool(_nearbyKey) ?? false,
      );

  @override
  Future<void> save(AppSettings settings) async {
    await _prefs.setBool(_darkModeKey, settings.darkMode);
    await _prefs.setBool(_notificationsKey, settings.notifications);
    await _prefs.setBool(_nearbyKey, settings.nearbyAlerts);
  }
}
