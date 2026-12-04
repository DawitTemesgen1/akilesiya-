import 'package:flutter/material.dart';

/// Enterprise Design System Color Tokens for Akilesiya
/// Palette: Sanctuary Royal Blue & Antique Gold (Harmonized with Logo)
class AppColors {
  // --- Brand Primary (Sanctuary Royal Blue — matches Akilesiya logo) ---
  static const Color primaryColor = Color(0xFF1B4B8A); // Sanctuary Royal Blue
  static const Color primaryDark = Color(0xFF133666); // Deep Hover/Pressed Blue
  static const Color primaryLight = Color(0xFF2B6CB0); // Soft Elevated Blue
  static const Color primaryTint = Color(0xFFEFF6FF); // Soft Blue Surface Tint

  // --- Dark Mode Primary (High-Contrast Crisp Sky Blue) ---
  static const Color darkPrimary = Color(0xFF60A5FA);
  static const Color darkPrimaryButton = Color(0xFF2563EB);

  // --- Restrained Accent (Antique Gold — max 10% usage for badges/highlights) ---
  static const Color accentColor = Color(0xFFC89B3C); // Antique Gold
  static const Color accentDark = Color(0xFFD4AF37); // Dark-Mode Gold
  static const Color accentSubdued = Color(0xFFFEF3C7); // Soft Gold Pill Tint

  // --- Light Mode Surfaces ---
  static const Color backgroundColor = Color(0xFFF8FAFC); // Crisp Slate-50 Canvas
  static const Color surfaceColor = Color(0xFFFFFFFF); // Pure White Cards
  static const Color surfaceElevated = Color(0xFFFFFFFF);
  static const Color inputFillLight = Color(0xFFF1F5F9); // Slate-100 Input Fill

  // --- Dark Mode Surfaces ---
  static const Color darkBackground = Color(0xFF0B1120); // Deep Midnight Canvas
  static const Color darkSurface = Color(0xFF131C31); // Elevated Dark Card
  static const Color darkSurfaceElevated = Color(0xFF1E293B);
  static const Color inputFillDark = Color(0xFF1A243B);

  // --- Borders & Dividers (1px Hairline Strokes) ---
  static const Color borderLight = Color(0xFFE2E8F0); // Slate-200
  static const Color borderSubtle = Color(0xFFF1F5F9); // Slate-100
  static const Color borderDark = Color(0xFF1E293B); // Slate-800
  static const Color dividerColor = Color(0xFFE2E8F0);

  // --- Typography ---
  static const Color textPrimary = Color(0xFF0F172A); // Slate-900
  static const Color textSecondary = Color(0xFF475569); // Slate-600
  static const Color textMuted = Color(0xFF94A3B8); // Slate-400
  static const Color textDarkPrimary = Color(0xFFF8FAFC); // Slate-50
  static const Color textDarkSecondary = Color(0xFF94A3B8); // Slate-400
  static const Color disabledColor = Color(0xFFCBD5E1); // Slate-300

  // --- Semantic Status Colors ---
  static const Color successColor = Color(0xFF10B981); // Emerald
  static const Color errorColor = Color(0xFFEF4444); // Coral Red
  static const Color warningColor = Color(0xFFF59E0B); // Warm Amber
  static const Color infoColor = Color(0xFF3B82F6); // Calm Blue
}
