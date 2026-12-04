import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Manages the application's theme mode (light/dark/system).
class ThemeProvider extends ChangeNotifier {
  static const String _themeModeKey = 'theme_mode';
  ThemeMode _themeMode = ThemeMode.light; // Default to clean Light Mode

  ThemeMode get themeMode => _themeMode;

  ThemeProvider() {
    _loadThemeMode();
  }

  /// Loads the saved theme mode from SharedPreferences.
  Future<void> _loadThemeMode() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedMode = prefs.getString(_themeModeKey);
      if (savedMode != null) {
        final loaded = ThemeMode.values.firstWhere(
          (mode) => mode.toString() == savedMode,
          orElse: () => ThemeMode.light,
        );
        if (_themeMode != loaded) {
          _themeMode = loaded;
          notifyListeners();
        }
      }
    } catch (e) {
      // If loading fails, use light default
      _themeMode = ThemeMode.light;
    }
  }

  /// Sets the theme mode and saves it to SharedPreferences.
  Future<void> setThemeMode(ThemeMode mode) async {
    if (_themeMode == mode) return;

    _themeMode = mode;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_themeModeKey, mode.toString());
    } catch (e) {
      // If saving fails, continue with the change anyway
      debugPrint('Failed to save theme mode: $e');
    }
  }

  /// Toggles between light and dark mode (skips system).
  Future<void> toggleTheme() async {
    if (_themeMode == ThemeMode.light) {
      await setThemeMode(ThemeMode.dark);
    } else {
      await setThemeMode(ThemeMode.light);
    }
  }

  /// Checks if dark mode is currently active.
  bool isDarkMode(BuildContext context) {
    if (_themeMode == ThemeMode.system) {
      return MediaQuery.of(context).platformBrightness == Brightness.dark;
    }
    return _themeMode == ThemeMode.dark;
  }

  // Dark Theme Colors (Monolith Slate — ጥቁር ድንጋይ)
  static const Color darkBackground = Color(0xFF0A0F15);
  static const Color darkSurface = Color(0xFF131921);
  static const Color darkPrimary = Color(0xFFA1A7AF);
  static const Color darkOnPrimary = Color(0xFF10171F);
  static const Color darkAccent = Color(0xFFD7A85B);
  static const Color darkOnSurface = Color(0xFFEDF0F4);
  static const Color darkSubtle = Color(0xFF92979E);

  // Light Theme Colors (Lalibela Rock — ላሊበላ ቀይ)
  static const Color lightBackground = Color(0xFFF9F3ED);
  static const Color lightSurface = Color(0xFFFFFDFB);
  static const Color lightPrimary = Color(0xFF8A1D18);
  static const Color lightOnPrimary = Color(0xFFFFFFFF);
  static const Color lightAccent = Color(0xFFAC7E2F);
  static const Color lightOnSurface = Color(0xFF231613);
  static const Color lightSubtle = Color(0xFF736764);

  // Common semantic colors
  static const Color successColor = Color(0xFF107537);
  static const Color warningColor = Color(0xFF7C5C0C);
  static const Color dangerColor = Color(0xFF963D6C);
  static const Color permissionColor = Color(0xFF0865A7);

  // Getters for current theme colors
  Color getBackgroundColor(BuildContext context) =>
      isDarkMode(context) ? darkBackground : lightBackground;

  Color getSurfaceColor(BuildContext context) =>
      isDarkMode(context) ? darkSurface : lightSurface;

  Color getPrimaryColor(BuildContext context) =>
      isDarkMode(context) ? darkPrimary : lightPrimary;

  Color getAccentColor(BuildContext context) =>
      isDarkMode(context) ? darkAccent : lightAccent;

  Color getOnSurfaceColor(BuildContext context) =>
      isDarkMode(context) ? darkOnSurface : lightOnSurface;

  Color getSubtleTextColor(BuildContext context) =>
      isDarkMode(context) ? darkSubtle : lightSubtle;
}
