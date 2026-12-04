import 'package:amde_haymanot_abalat_guday/core/constants/app_colors.dart';
import 'package:amde_haymanot_abalat_guday/core/providers/theme_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

/// Builds the unified Material 3 ThemeData for Light (Lalibela Rock)
/// and Dark (Monolith Slate) modes.
class AppThemeBuilder {
  AppThemeBuilder._();

  static ThemeData build(bool isDark) {
    final brightness = isDark ? Brightness.dark : Brightness.light;
    final primaryColor =
        isDark ? ThemeProvider.darkPrimary : ThemeProvider.lightPrimary;
    final onPrimaryColor =
        isDark ? ThemeProvider.darkOnPrimary : ThemeProvider.lightOnPrimary;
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
        isDark ? AppColors.darkSurface : AppColors.surfaceColor;
    final borderColor =
        isDark ? AppColors.darkBorder : AppColors.borderColor;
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
        onPrimary: onPrimaryColor,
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
        titleTextStyle: GoogleFonts.notoSansEthiopic(
          color: appBarTextColor,
          fontSize: 19,
          fontWeight: FontWeight.w600,
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      tabBarTheme: TabBarThemeData(
        labelColor: Colors.white,
        unselectedLabelColor: Colors.white70,
        indicatorColor: accentColor,
        labelStyle: GoogleFonts.notoSansEthiopic(fontWeight: FontWeight.bold),
        unselectedLabelStyle: GoogleFonts.notoSansEthiopic(),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryColor,
          foregroundColor: onPrimaryColor,
          elevation: 0,
          minimumSize: const Size(88, 50),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: GoogleFonts.notoSansEthiopic(
            fontWeight: FontWeight.w600,
            fontSize: 15,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: inputFillColor,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: borderColor),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: borderColor),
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
            bodyLarge:
                GoogleFonts.notoSansEthiopic(color: textColor, height: 1.5),
            bodyMedium:
                GoogleFonts.notoSansEthiopic(color: textColor, height: 1.5),
            titleLarge: GoogleFonts.notoSerifEthiopic(
              color: textColor,
              fontWeight: FontWeight.bold,
            ),
            titleMedium: GoogleFonts.notoSansEthiopic(
              color: textColor,
              fontWeight: FontWeight.w600,
            ),
            headlineSmall: GoogleFonts.notoSerifEthiopic(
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
          side: BorderSide(color: borderColor, width: 1),
        ),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: surfaceColor,
        selectedItemColor: isDark ? accentColor : primaryColor,
        unselectedItemColor: secondaryTextColor,
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: surfaceColor,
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
