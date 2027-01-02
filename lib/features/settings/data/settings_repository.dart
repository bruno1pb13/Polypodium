import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/notifications/notification_service.dart';
import '../../plants/presentation/providers/plants_providers.dart';
import '../../weather/domain/local_watering_rules.dart';
import '../../weather/domain/temperature_alert.dart';

class SettingsRepository {
  static const _notificationsEnabledKey = 'notifications_enabled';
  static const _notificationTimeKey = 'notification_time_minutes';
  static const _transparencyEnabledKey = 'transparency_enabled';
  static const _themeModeKey = 'theme_mode';
  static const _syncServerUrlKey = 'sync_server_url';
  static const _autoSyncEnabledKey = 'auto_sync_enabled';
  static const _introSeenKey = 'intro_seen';
  static const _otherPlatformCardDismissedKey =
      'other_platform_card_dismissed';
  static const _localWeatherEnabledKey = 'local_weather_enabled';
  static const _temperatureAlertsEnabledKey = 'temperature_alerts_enabled';
  static const _temperatureAlertColdKey = 'temperature_alert_cold';
  static const _temperatureAlertHeatKey = 'temperature_alert_heat';
  static const _localWateringRulesKey = 'local_watering_rules';

  final SharedPreferences _prefs;

  SettingsRepository(this._prefs);

  bool areNotificationsEnabled() {
    return _prefs.getBool(_notificationsEnabledKey) ?? true;
  }

  Future<void> setNotificationsEnabled(bool enabled) async {
    await _prefs.setBool(_notificationsEnabledKey, enabled);
  }

  /// Time of day watering reminders are shown at, as (hour, minute).
  ({int hour, int minute}) getNotificationTime() {
    final minutes = _prefs.getInt(_notificationTimeKey) ??
        NotificationService.defaultTimeMinutes;
    return (hour: minutes ~/ 60, minute: minutes % 60);
  }

  Future<void> setNotificationTime(int hour, int minute) async {
    await _prefs.setInt(_notificationTimeKey, hour * 60 + minute);
  }

  bool isTransparencyEnabled() {
    return _prefs.getBool(_transparencyEnabledKey) ?? true;
  }

  Future<void> setTransparencyEnabled(bool enabled) async {
    await _prefs.setBool(_transparencyEnabledKey, enabled);
  }

  String getThemeMode() {
    return _prefs.getString(_themeModeKey) ?? 'system';
  }

  Future<void> setThemeMode(String themeMode) async {
    await _prefs.setString(_themeModeKey, themeMode);
  }

  String? getSyncServerUrl() => _prefs.getString(_syncServerUrlKey);

  Future<void> setSyncServerUrl(String? url) async {
    if (url == null) {
      await _prefs.remove(_syncServerUrlKey);
    } else {
      await _prefs.setString(_syncServerUrlKey, url);
    }
  }

  bool hasSeenIntro() => _prefs.getBool(_introSeenKey) ?? false;

  Future<void> setIntroSeen() async {
    await _prefs.setBool(_introSeenKey, true);
  }

  /// Whether the dashboard card offering the app on the other kind of device
  /// (phone or computer) was turned off with "don't show again".
  bool isOtherPlatformCardDismissed() =>
      _prefs.getBool(_otherPlatformCardDismissedKey) ?? false;

  Future<void> dismissOtherPlatformCard() async {
    await _prefs.setBool(_otherPlatformCardDismissedKey, true);
  }

  bool isAutoSyncEnabled() => _prefs.getBool(_autoSyncEnabledKey) ?? true;

  Future<void> setAutoSyncEnabled(bool enabled) async {
    await _prefs.setBool(_autoSyncEnabledKey, enabled);
  }

  /// Whether the local workspace fetches forecasts from Open-Meteo, which
  /// sends it the coordinates of its locations. Off until the user turns
  /// it on; a workspace with a server never fetches them itself.
  bool isLocalWeatherEnabled() =>
      _prefs.getBool(_localWeatherEnabledKey) ?? false;

  Future<void> setLocalWeatherEnabled(bool enabled) async {
    await _prefs.setBool(_localWeatherEnabledKey, enabled);
  }

  /// The watering rules the local workspace's weather advice uses: only
  /// the ones the user changed (see LocalWateringRules).
  LocalWateringRules getLocalWateringRules() =>
      LocalWateringRules.fromJson(_prefs.getString(_localWateringRulesKey));

  Future<void> setLocalWateringRules(LocalWateringRules rules) async {
    if (rules.overrides.isEmpty) {
      await _prefs.remove(_localWateringRulesKey);
    } else {
      await _prefs.setString(_localWateringRulesKey, rules.toJson());
    }
  }

  /// The dashboard's cold and heat alerts on this device. Without a forecast
  /// they show nothing, so they only start working once the weather is on.
  TemperatureAlertSettings getTemperatureAlertSettings() {
    int read(String key, int fallback, ({int min, int max}) limits) =>
        (_prefs.getInt(key) ?? fallback).clamp(limits.min, limits.max);
    return TemperatureAlertSettings(
      enabled: _prefs.getBool(_temperatureAlertsEnabledKey) ?? true,
      coldAt: read(
          _temperatureAlertColdKey,
          TemperatureAlertSettings.defaultColdAt,
          TemperatureAlertSettings.coldLimits),
      heatAt: read(
          _temperatureAlertHeatKey,
          TemperatureAlertSettings.defaultHeatAt,
          TemperatureAlertSettings.heatLimits),
    );
  }

  Future<void> setTemperatureAlertSettings(
      TemperatureAlertSettings settings) async {
    await _prefs.setBool(_temperatureAlertsEnabledKey, settings.enabled);
    await _prefs.setInt(_temperatureAlertColdKey, settings.coldAt);
    await _prefs.setInt(_temperatureAlertHeatKey, settings.heatAt);
  }

  /// Goes through the same path as every plant mutation, so the recurring
  /// care reminders are rescheduled along with irrigation and pesticide.
  Future<void> rescheduleAllNotifications(Ref ref) =>
      ref.read(plantsRepositoryProvider).rescheduleNotifications();
}
