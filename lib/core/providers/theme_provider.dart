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
        _themeMode = ThemeMode.values.firstWhere(
          (mode) => mode.toString() == savedMode,
          orElse: () => ThemeMode.light,
        );
        // Don't call notifyListeners here to avoid triggering rebuilds during init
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

  // Dark Theme Colors (Sanctuary Royal Blue & Antique Gold)
  static const Color darkBackground = Color(0xFF0B1120); // Deep Midnight Canvas
  static const Color darkSurface = Color(0xFF131C31); // Elevated Dark Card
  static const Color darkPrimary = Color(0xFF60A5FA); // Crisp Sky Blue
  static const Color darkAccent = Color(0xFFD4AF37); // Antique Gold
  static const Color darkOnSurface = Color(0xFFF8FAFC);
  static const Color darkSubtle = Color(0xFF94A3B8);

  // Light Theme Colors (Sanctuary Royal Blue & Antique Gold)
  static const Color lightBackground = Color(0xFFF8FAFC); // Crisp Canvas
  static const Color lightSurface = Colors.white;
  static const Color lightPrimary = Color(0xFF1B4B8A); // Sanctuary Royal Blue
  static const Color lightAccent = Color(0xFFC89B3C); // Antique Gold Accent
  static const Color lightOnSurface = Color(0xFF0F172A);
  static const Color lightSubtle = Color(0xFF475569);

  // Common semantic colors
  static const Color successColor = Color(0xFF10B981);
  static const Color warningColor = Color(0xFFF59E0B);
  static const Color dangerColor = Color(0xFFEF4444);
  static const Color permissionColor = Color(0xFF3B82F6);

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
