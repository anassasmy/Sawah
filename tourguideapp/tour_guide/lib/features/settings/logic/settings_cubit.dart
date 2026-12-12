import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/services/notifications_service.dart';
import '../../../core/services/proximity_service.dart';
import '../data/settings_repository.dart';

/// Dark mode, notifications and nearby alerts (Flutter Advanced - Session 3: Cubit).
class SettingsCubit extends Cubit<AppSettings> {
  SettingsCubit(this._repository, this._notifications, this._proximity) : super(const AppSettings());

  final SettingsRepository _repository;
  final NotificationsService _notifications;
  final ProximityService _proximity;

  Future<void> load() async {
    final settings = await _repository.load();
    emit(settings);
    await _notifications.setEnabled(settings.notifications);
    // Location is not started here. It used to be, which meant a cold start
    // could ask for the user's location before they did anything. It starts
    // when the switch is turned on, or when the map opens with it already on.
  }

  Future<void> setDarkMode(bool value) => _update(state.copyWith(darkMode: value));

  Future<void> setNotifications(bool value) async {
    await _update(state.copyWith(notifications: value));
    await _notifications.setEnabled(value);
  }

  /// Returns false when it could not be turned on (no location permission).
  Future<bool> setNearbyAlerts(bool value) async {
    if (value && !await _proximity.start()) return false;
    if (!value) _proximity.stop();
    await _update(state.copyWith(nearbyAlerts: value));
    return true;
  }

  Future<void> _update(AppSettings settings) async {
    emit(settings);
    await _repository.save(settings);
  }
}
