import 'package:amde_haymanot_abalat_guday/core/constants/app_colors.dart';
import 'package:amde_haymanot_abalat_guday/core/providers/theme_provider.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

/// Uniform Admin UX helpers shared across all management screens:
/// - Destructive delete / unlink confirmation dialog
/// - Consistent success / error feedback snackbars
/// - Standard AppBar "Manage Section Admins / Promote Admin" action button
class AdminUxHelpers {
  AdminUxHelpers._();

  /// Shows a uniform Amharic confirmation dialog before any destructive action
  /// (delete, unlink, remove). Returns `true` only if the admin explicitly confirms.
  static Future<bool> confirmDelete(
    BuildContext context, {
    required String title,
    required String message,
    String confirmLabel = 'አጥፋ',
    String cancelLabel = 'ተወው',
    IconData icon = Icons.delete_outline_rounded,
  }) async {
    final isDark =
        Provider.of<ThemeProvider>(context, listen: false).isDarkMode(context);
    final cardBg = isDark ? AppColors.darkSurface : AppColors.surfaceColor;
    final border = isDark ? AppColors.darkBorder : AppColors.borderColor;
    final textPrimary =
        isDark ? AppColors.textDarkPrimary : AppColors.textPrimary;
    final textSecondary =
        isDark ? AppColors.textDarkSecondary : AppColors.textSecondary;
    final danger = isDark ? AppColors.dangerDark : AppColors.dangerLight;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: cardBg,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: border),
        ),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: danger.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: danger, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                style: GoogleFonts.notoSerifEthiopic(
                  fontSize: 16.5,
                  fontWeight: FontWeight.w700,
                  color: textPrimary,
                ),
              ),
            ),
          ],
        ),
        content: Text(
          message,
          style: GoogleFonts.notoSansEthiopic(
            fontSize: 13.5,
            color: textSecondary,
            height: 1.5,
          ),
        ),
        actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(
              cancelLabel,
              style: GoogleFonts.notoSansEthiopic(
                fontWeight: FontWeight.w600,
                color: textSecondary,
              ),
            ),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: danger,
              foregroundColor: isDark ? AppColors.darkOnPrimary : Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: Text(
              confirmLabel,
              style: GoogleFonts.notoSansEthiopic(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
    return confirmed == true;
  }

  /// Displays a clean, consistent feedback banner for admin actions.
  static void showFeedback(
    BuildContext context, {
    required String message,
    bool isError = false,
  }) {
    final isDark =
        Provider.of<ThemeProvider>(context, listen: false).isDarkMode(context);
    final bg = isError
        ? (isDark ? AppColors.dangerDark : AppColors.dangerLight)
        : (isDark ? AppColors.successDark : AppColors.successLight);
    final fg = isDark ? AppColors.darkOnPrimary : Colors.white;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: bg,
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          content: Row(
            children: [
              Icon(
                isError
                    ? Icons.error_outline_rounded
                    : Icons.check_circle_outline_rounded,
                color: fg,
                size: 20,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  message,
                  style: GoogleFonts.notoSansEthiopic(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: fg,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
  }

  /// Uniform AppBar action button for promoting / managing section admins
  /// across Attendance, Grade, Library, Plan, Post, and Learning screens.
  static Widget sectionAdminAction({
    required BuildContext context,
    required VoidCallback onPressed,
    String tooltip = 'የክፍል አስተዳዳሪዎችን አስተዳድር',
  }) {
    final isDark =
        Provider.of<ThemeProvider>(context, listen: false).isDarkMode(context);
    final accent = isDark ? AppColors.darkPrimary : AppColors.primaryColor;
    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      icon: Icon(Icons.admin_panel_settings_rounded, color: accent),
    );
  }
}
