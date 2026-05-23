import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum AppThemeId { dark, light, amoled, purple, ocean, forest }

/// Manages app-wide theme state and persists the preference.
class ThemeProvider extends ChangeNotifier {
  static const _prefKey = 'appThemeId';

  AppThemeId _themeId = AppThemeId.dark;

  AppThemeId get themeId => _themeId;

  // Convenience getters used throughout the app
  bool get isDark => _themeId != AppThemeId.light;

  ThemeMode get themeMode =>
      _themeId == AppThemeId.light ? ThemeMode.light : ThemeMode.dark;

  ThemeProvider() {
    _loadPreference();
  }

  void setTheme(AppThemeId id) {
    _themeId = id;
    _savePreference();
    notifyListeners();
  }

  // Keep old toggleTheme so existing screens don't break
  void toggleTheme() {
    _themeId =
        _themeId == AppThemeId.light ? AppThemeId.dark : AppThemeId.light;
    _savePreference();
    notifyListeners();
  }

  Future<void> _loadPreference() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_prefKey);
    if (saved != null) {
      _themeId = AppThemeId.values.firstWhere(
        (e) => e.name == saved,
        orElse: () => AppThemeId.dark,
      );
    }
    notifyListeners();
  }

  Future<void> _savePreference() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefKey, _themeId.name);
  }
}
