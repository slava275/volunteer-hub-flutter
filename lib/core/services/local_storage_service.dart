import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Сервіс локального збереження налаштувань та даних профілю на пристрої.
class LocalStorageService {
  LocalStorageService._(this._prefs);

  static const _keyThemeMode = 'app_theme_mode';
  static const _keyUserPhone = 'profile_phone';
  static const _keyUserBirthDate = 'profile_birth_date';
  static const _keyEventsStatusFilter = 'events_status_filter';

  final SharedPreferences _prefs;

  static Future<LocalStorageService> init() async {
    final prefs = await SharedPreferences.getInstance();
    return LocalStorageService._(prefs);
  }

  ThemeMode getThemeMode() {
    final raw = _prefs.getString(_keyThemeMode);
    switch (raw) {
      case 'dark':
        return ThemeMode.dark;
      case 'light':
      default:
        return ThemeMode.light;
    }
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    await _prefs.setString(
      _keyThemeMode,
      mode == ThemeMode.dark ? 'dark' : 'light',
    );
  }

  String getUserPhone() =>
      _prefs.getString(_keyUserPhone) ?? '+380 50 123 4567';

  Future<void> setUserPhone(String phone) async {
    await _prefs.setString(_keyUserPhone, phone.trim());
  }

  String getUserBirthDate() =>
      _prefs.getString(_keyUserBirthDate) ?? '14.05.1992';

  Future<void> setUserBirthDate(String birthDate) async {
    await _prefs.setString(_keyUserBirthDate, birthDate.trim());
  }

  String? getEventsStatusFilter() => _prefs.getString(_keyEventsStatusFilter);

  Future<void> setEventsStatusFilter(String? status) async {
    if (status == null) {
      await _prefs.remove(_keyEventsStatusFilter);
    } else {
      await _prefs.setString(_keyEventsStatusFilter, status);
    }
  }
}
