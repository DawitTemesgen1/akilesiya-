import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // --- Light Theme Colors (Sanctuary Royal Blue & Antique Gold) ---
  static const Color primary = Color(0xFF1B4B8A); // Sanctuary Royal Blue
  static const Color primaryLight = Color(0xFFEFF6FF);
  static const Color accent = Color(0xFFC89B3C); // Antique Gold
  static const Color background = Color(0xFFF8FAFC);
  static const Color surface = Colors.white;
  static const Color onSurface = Color(0xFF0F172A);

  // --- Dark Theme Colors ---
  static const Color darkBackground = Color(0xFF0B1120); // Deep Midnight Canvas
  static const Color darkSurface = Color(0xFF131C31); // Elevated Dark Card
  static const Color darkOnSurface = Color(0xFFF8FAFC);
  static const Color darkPrimary = Color(0xFF60A5FA); // Crisp Sky Blue
  static const Color darkAccent = Color(0xFFD4AF37); // Antique Gold

  // --- Text Colors (Light) ---
  static const Color textPrimary = Color(0xFF0F172A);
  static const Color textSecondary = Color(0xFF64748B); // Slate 500
  static const Color textLight = Colors.white;

  // --- Text Colors (Dark) ---
  static const Color darkTextPrimary = Color(0xFFF8FAFC);
  static const Color darkTextSecondary = Color(0xFF94A3B8); // Slate 400

  // --- Semantic Colors ---
  static const Color success = Color(0xFF10B981);
  static const Color danger = Color(0xFFEF4444);
  static const Color warning = Color(0xFFF59E0B);
  static const Color info = Color(0xFF3B82F6);

  // --- Text Styles for Light Theme ---
  static final TextStyle headline1 = GoogleFonts.poppins(
    fontSize: 24,
    fontWeight: FontWeight.bold,
    color: textPrimary,
  );

  static final TextStyle headline2 = GoogleFonts.poppins(
    fontSize: 18,
    fontWeight: FontWeight.bold,
    color: textPrimary,
  );

  static final TextStyle bodyText = GoogleFonts.lato(
    fontSize: 14,
    color: textSecondary,
    height: 1.5,
  );

  static final TextStyle chipText = GoogleFonts.poppins(
    fontSize: 10,
    fontWeight: FontWeight.bold,
    color: textPrimary,
  );

  // --- Text Styles for Dark Theme ---
  static final TextStyle darkHeadline1 = GoogleFonts.poppins(
    fontSize: 24,
    fontWeight: FontWeight.bold,
    color: darkTextPrimary,
  );

  static final TextStyle darkHeadline2 = GoogleFonts.poppins(
    fontSize: 18,
    fontWeight: FontWeight.bold,
    color: darkTextPrimary,
  );

  static final TextStyle darkBodyText = GoogleFonts.lato(
    fontSize: 14,
    color: darkTextSecondary,
    height: 1.5,
  );
}
