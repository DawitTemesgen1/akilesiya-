import 'dart:async';

import 'package:amde_haymanot_abalat_guday/core/constants/app_colors.dart';
import 'package:amde_haymanot_abalat_guday/core/providers/user_provider.dart';
import 'package:amde_haymanot_abalat_guday/features/auth/presentation/widgets/auth_brand_widgets.dart';
import 'package:amde_haymanot_abalat_guday/l10n/app_localizations.dart';
import 'package:animate_do/animate_do.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  bool _isMinTimePassed = false;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    // Crisp 1.8s splash so the app feels fast and responsive
    _timer = Timer(const Duration(milliseconds: 1800), () {
      if (mounted) {
        setState(() => _isMinTimePassed = true);
        _attemptNavigation();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _attemptNavigation() {
    if (!mounted) return;
    final userProvider = context.read<UserProvider>();

    if (_isMinTimePassed && !userProvider.isLoading) {
      if (userProvider.isLoggedIn) {
        context.go('/home');
      } else {
        context.go('/start');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    context.watch<UserProvider>();
    final l10n = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final bgColor =
        isDark ? AppColors.darkBackground : AppColors.backgroundColor;
    final primary = isDark ? AppColors.darkPrimary : AppColors.primaryColor;
    final textPrimary =
        isDark ? AppColors.textDarkPrimary : AppColors.textPrimary;
    final textSecondary =
        isDark ? AppColors.textDarkSecondary : AppColors.textSecondary;
    final gold = isDark ? AppColors.accentDark : AppColors.accentColor;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _attemptNavigation();
    });

    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: Stack(
          children: [
            Center(
              child: FadeIn(
                duration: const Duration(milliseconds: 450),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const AuthLogoBadge(size: 104, useHero: true),
                    const SizedBox(height: 24),
                    Text(
                      l10n.appName,
                      style: GoogleFonts.notoSerifEthiopic(
                        fontSize: 32,
                        fontWeight: FontWeight.w700,
                        color: textPrimary,
                        height: 1.2,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      width: 36,
                      height: 2,
                      decoration: BoxDecoration(
                        color: gold,
                        borderRadius: BorderRadius.circular(1),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      'የሰንበት ትምህርት ቤት አባላት ፖርታል',
                      style: GoogleFonts.notoSansEthiopic(
                        fontSize: 13.5,
                        color: textSecondary,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 44,
              child: Center(
                child: SizedBox(
                  width: 120,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(2),
                    child: LinearProgressIndicator(
                      minHeight: 2,
                      backgroundColor: primary.withValues(alpha: 0.14),
                      valueColor: AlwaysStoppedAnimation<Color>(gold),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
