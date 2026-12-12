/// The user's app settings.
class AppSettings {
  const AppSettings({this.darkMode = false, this.notifications = true, this.nearbyAlerts = false});

  final bool darkMode;
  final bool notifications;

  /// Notify me when I'm near a place (needs location).
  final bool nearbyAlerts;

  AppSettings copyWith({bool? darkMode, bool? notifications, bool? nearbyAlerts}) => AppSettings(
        darkMode: darkMode ?? this.darkMode,
        notifications: notifications ?? this.notifications,
        nearbyAlerts: nearbyAlerts ?? this.nearbyAlerts,
      );
}

/// Saves the settings. [PrefsSettingsRepository] is the real one;
/// [MockSettingsRepository] is for testing.
abstract class SettingsRepository {
  Future<AppSettings> load();

  Future<void> save(AppSettings settings);
}

/// Test repository that keeps the settings in memory.
class MockSettingsRepository implements SettingsRepository {
  AppSettings _settings = const AppSettings();

  @override
  Future<AppSettings> load() async => _settings;

  @override
  Future<void> save(AppSettings settings) async => _settings = settings;
}
