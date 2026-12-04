import 'package:amde_haymanot_abalat_guday/core/providers/theme_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

/// Builds the unified Material 3 ThemeData for Light and Dark modes
/// using the Sanctuary Royal Blue & Antique Gold palette.
class AppThemeBuilder {
  AppThemeBuilder._();

  static ThemeData build(bool isDark) {
    final brightness = isDark ? Brightness.dark : Brightness.light;
    final primaryColor =
        isDark ? ThemeProvider.darkPrimary : ThemeProvider.lightPrimary;
    final accentColor =
        isDark ? ThemeProvider.darkAccent : ThemeProvider.lightAccent;

    final scaffoldBg =
        isDark ? ThemeProvider.darkBackground : ThemeProvider.lightBackground;
    final surfaceColor =
        isDark ? ThemeProvider.darkSurface : ThemeProvider.lightSurface;
    final textColor =
        isDark ? ThemeProvider.darkOnSurface : ThemeProvider.lightOnSurface;
    final secondaryTextColor =
        isDark ? ThemeProvider.darkSubtle : ThemeProvider.lightSubtle;
    final inputFillColor =
        isDark ? const Color(0xFF1A243B) : const Color(0xFFFFFFFF);
    final appBarColor = isDark ? ThemeProvider.darkSurface : primaryColor;
    const appBarTextColor = Colors.white;

    final baseTextTheme =
        isDark ? Typography.whiteHelsinki : Typography.blackHelsinki;

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      primaryColor: primaryColor,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primaryColor,
        primary: primaryColor,
        secondary: accentColor,
        brightness: brightness,
        surface: scaffoldBg,
        onSurface: textColor,
        onPrimary: Colors.white,
        onSecondary: primaryColor,
      ),
      scaffoldBackgroundColor: scaffoldBg,
      appBarTheme: AppBarTheme(
        backgroundColor: appBarColor,
        foregroundColor: appBarTextColor,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: isDark ? 0 : 2,
        systemOverlayStyle:
            isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
        titleTextStyle: GoogleFonts.poppins(
          color: appBarTextColor,
          fontSize: 20,
          fontWeight: FontWeight.w600,
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      tabBarTheme: TabBarThemeData(
        labelColor: Colors.white,
        unselectedLabelColor: Colors.white70,
        indicatorColor: accentColor,
        labelStyle: GoogleFonts.poppins(fontWeight: FontWeight.bold),
        unselectedLabelStyle: GoogleFonts.poppins(),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: isDark ? const Color(0xFF2563EB) : primaryColor,
          foregroundColor: Colors.white,
          elevation: 0,
          minimumSize: const Size(88, 50),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle:
              GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 15),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: inputFillColor,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: isDark ? const Color(0xFF1E293B) : const Color(0xFFE2E8F0),
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: isDark ? const Color(0xFF1E293B) : const Color(0xFFE2E8F0),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: primaryColor, width: 1.5),
        ),
        labelStyle: TextStyle(color: secondaryTextColor),
        floatingLabelStyle: TextStyle(color: primaryColor),
        hintStyle: TextStyle(color: secondaryTextColor),
      ),
      textTheme: baseTextTheme
          .copyWith(
            bodyLarge: GoogleFonts.poppins(color: textColor, height: 1.5),
            bodyMedium: GoogleFonts.poppins(color: textColor, height: 1.5),
            titleLarge: GoogleFonts.poppins(
              color: textColor,
              fontWeight: FontWeight.bold,
            ),
            titleMedium: GoogleFonts.poppins(
              color: textColor,
              fontWeight: FontWeight.w600,
            ),
            headlineSmall: GoogleFonts.poppins(
              color: textColor,
              fontWeight: FontWeight.bold,
            ),
          )
          .apply(
            bodyColor: textColor,
            displayColor: textColor,
          ),
      cardTheme: CardThemeData(
        color: surfaceColor,
        elevation: isDark ? 2 : 0,
        shadowColor: Colors.black.withValues(alpha: isDark ? 0.3 : 0.04),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: isDark ? const Color(0xFF2E3A4E) : const Color(0xFFE2E8F0),
            width: 1,
          ),
        ),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: isDark ? surfaceColor : Colors.white,
        selectedItemColor: isDark ? accentColor : primaryColor,
        unselectedItemColor: secondaryTextColor,
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: isDark ? surfaceColor : Colors.white,
        selectedIconTheme:
            IconThemeData(color: isDark ? accentColor : primaryColor),
        unselectedIconTheme: IconThemeData(color: secondaryTextColor),
        selectedLabelTextStyle:
            TextStyle(color: isDark ? accentColor : primaryColor),
        unselectedLabelTextStyle: TextStyle(color: secondaryTextColor),
      ),
    );
  }
}
