import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsProvider extends ChangeNotifier {
  static const String _themeKey = 'theme_mode';
  static const String _notificationsKey = 'notifications_enabled';
  static const String _autoTestKey = 'auto_test_enabled';

  SharedPreferences? _prefs;
  ThemeMode _themeMode = ThemeMode.dark;
  bool _notifications = true;
  bool _autoTest = false;

  ThemeMode get themeMode => _themeMode;
  bool get notificationsEnabled => _notifications;
  bool get autoTestEnabled => _autoTest;
  bool get isDarkMode => _themeMode == ThemeMode.dark;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    
    final themeIndex = _prefs?.getInt(_themeKey) ?? 1;
    _themeMode = ThemeMode.values[themeIndex];
    
    _notifications = _prefs?.getBool(_notificationsKey) ?? true;
    _autoTest = _prefs?.getBool(_autoTestKey) ?? false;
    
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    await _prefs?.setInt(_themeKey, mode.index);
    notifyListeners();
  }

  Future<void> toggleTheme() async {
    final newMode = _themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    await setThemeMode(newMode);
  }

  Future<void> setNotifications(bool value) async {
    _notifications = value;
    await _prefs?.setBool(_notificationsKey, value);
    notifyListeners();
  }

  Future<void> setAutoTest(bool value) async {
    _autoTest = value;
    await _prefs?.setBool(_autoTestKey, value);
    notifyListeners();
  }
}