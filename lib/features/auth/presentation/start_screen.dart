import 'package:animate_do/animate_do.dart';
import 'package:amde_haymanot_abalat_guday/core/constants/app_colors.dart';
import 'package:amde_haymanot_abalat_guday/l10n/app_localizations.dart';
import 'package:amde_haymanot_abalat_guday/core/providers/language_provider.dart';
import 'package:amde_haymanot_abalat_guday/core/providers/theme_provider.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

class StartScreen extends StatelessWidget {
  const StartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final bgColor =
        isDark ? AppColors.darkBackground : AppColors.backgroundColor;
    final surfaceColor =
        isDark ? AppColors.darkSurface : AppColors.surfaceColor;
    final borderColor = isDark ? AppColors.borderDark : AppColors.borderLight;
    final primary = isDark ? AppColors.darkPrimary : AppColors.primaryColor;
    final buttonBg =
        isDark ? AppColors.darkPrimaryButton : AppColors.primaryColor;
    final goldAccent = isDark ? AppColors.accentDark : AppColors.accentColor;
    final textPrimary =
        isDark ? AppColors.textDarkPrimary : AppColors.textPrimary;
    final textSecondary =
        isDark ? AppColors.textDarkSecondary : AppColors.textSecondary;

    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: IntrinsicHeight(
                  child: Column(
                    children: [
                      // Header with Theme & Language Controls
                      Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 20, vertical: 16),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            _buildThemeToggle(
                              context,
                              isDark: isDark,
                              surfaceColor: surfaceColor,
                              borderColor: borderColor,
                              iconColor: primary,
                            ),
                            const SizedBox(width: 8),
                            _buildLanguageToggle(
                              context,
                              surfaceColor: surfaceColor,
                              borderColor: borderColor,
                              activeColor: primary,
                              textColor: textPrimary,
                            ),
                          ],
                        ),
                      ),

                      const Spacer(flex: 1),

                      // Brand Identity & Welcome Copy
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 32),
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 420),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              FadeIn(
                                duration: const Duration(milliseconds: 300),
                                child: Container(
                                  height: 112,
                                  width: 112,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: Colors.white,
                                    border: Border.all(
                                      color: goldAccent.withValues(alpha: 0.45),
                                      width: 2,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: const Color(0xFF0F172A)
                                            .withValues(
                                                alpha: isDark ? 0.35 : 0.08),
                                        blurRadius: 20,
                                        offset: const Offset(0, 8),
                                      ),
                                    ],
                                  ),
                                  padding: const EdgeInsets.all(16),
                                  child: Image.asset(
                                    'assets/images/logo.png',
                                    fit: BoxFit.contain,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 28),
                              Text(
                                l10n.appName,
                                textAlign: TextAlign.center,
                                style: GoogleFonts.poppins(
                                  fontSize: 30,
                                  fontWeight: FontWeight.w700,
                                  color: primary,
                                  letterSpacing: 0.4,
                                ),
                              ),
                              const SizedBox(height: 12),
                              Container(
                                width: 40,
                                height: 3,
                                decoration: BoxDecoration(
                                  color: goldAccent,
                                  borderRadius: BorderRadius.circular(2),
                                ),
                              ),
                              const SizedBox(height: 16),
                              Text(
                                l10n.startWelcome,
                                textAlign: TextAlign.center,
                                style: GoogleFonts.notoSansEthiopic(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w600,
                                  color: textPrimary,
                                  height: 1.4,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                l10n.startDescription,
                                textAlign: TextAlign.center,
                                style: GoogleFonts.notoSansEthiopic(
                                  fontSize: 14,
                                  color: textSecondary,
                                  height: 1.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      const Spacer(flex: 2),

                      // Primary CTA (Admin-Provisioned Portal — No Public Sign Up)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 400),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              ElevatedButton(
                                onPressed: () => context.push('/login'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: buttonBg,
                                  foregroundColor: Colors.white,
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 16),
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  textStyle: GoogleFonts.notoSansEthiopic(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                child: Text(l10n.loginButton),
                              ),
                              const SizedBox(height: 16),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 14, vertical: 12),
                                decoration: BoxDecoration(
                                  color: surfaceColor,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: borderColor),
                                ),
                                child: Row(
                                  children: [
                                    Icon(Icons.badge_outlined,
                                        size: 18, color: goldAccent),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Text(
                                        Localizations.localeOf(context)
                                                    .languageCode ==
                                                'am'
                                            ? 'መለያ ቁጥርዎን እና የይለፍ ቃልዎን ከሰንበት ትምህርት ቤት አስተዳዳሪ ይቀበሉ።'
                                            : 'Member accounts are created by your Sunday School administrator. Sign in with your assigned Member ID.',
                                        style: GoogleFonts.notoSansEthiopic(
                                          fontSize: 12,
                                          color: textSecondary,
                                          height: 1.45,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildThemeToggle(
    BuildContext context, {
    required bool isDark,
    required Color surfaceColor,
    required Color borderColor,
    required Color iconColor,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderColor),
      ),
      child: InkWell(
        onTap: () => context.read<ThemeProvider>().toggleTheme(),
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Icon(
            isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
            size: 18,
            color: iconColor,
          ),
        ),
      ),
    );
  }

  Widget _buildLanguageToggle(
    BuildContext context, {
    required Color surfaceColor,
    required Color borderColor,
    required Color activeColor,
    required Color textColor,
  }) {
    return Consumer<LanguageProvider>(
      builder: (context, languageProvider, child) {
        final isAmharic = languageProvider.currentLocale.languageCode == 'am';
        return Container(
          decoration: BoxDecoration(
            color: surfaceColor,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: borderColor),
          ),
          child: InkWell(
            onTap: () => languageProvider.toggleLocale(),
            borderRadius: BorderRadius.circular(20),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.language, size: 18, color: activeColor),
                  const SizedBox(width: 6),
                  Text(
                    isAmharic ? 'English' : 'አማርኛ',
                    style: GoogleFonts.poppins(
                      color: textColor,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
