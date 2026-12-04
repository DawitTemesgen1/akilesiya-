import 'package:amde_haymanot_abalat_guday/core/constants/app_colors.dart';
import 'package:amde_haymanot_abalat_guday/core/providers/theme_provider.dart';
import 'package:amde_haymanot_abalat_guday/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

/// Welcome Screen — Grounded in Ethiopian Sanctuary Arch Geometry & Brana Craft.
/// One bold architectural focal point (the Sanctuary Arch header), everything else quiet.
class StartScreen extends StatelessWidget {
  const StartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final bgColor =
        isDark ? AppColors.darkBackground : AppColors.backgroundColor;
    final titleColor =
        isDark ? AppColors.textDarkPrimary : AppColors.textPrimary;
    final bodyColor =
        isDark ? AppColors.textDarkSecondary : AppColors.textSecondary;
    final buttonBg =
        isDark ? AppColors.darkPrimary : AppColors.primaryColor;
    final buttonFg =
        isDark ? AppColors.darkOnPrimary : AppColors.onPrimary;
    final archBg = isDark ? AppColors.darkSurface2 : AppColors.primaryColor;
    final goldHairline =
        isDark ? AppColors.accentDark : AppColors.accentColor;

    return Scaffold(
      backgroundColor: bgColor,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final archHeight = (constraints.maxHeight * 0.44).clamp(240.0, 360.0);

          return SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: IntrinsicHeight(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // The ONE memorable visual element: Sanctuary Arch Header
                    SizedBox(
                      height: archHeight,
                      child: Stack(
                        children: [
                          Positioned.fill(
                            child: CustomPaint(
                              painter: _SanctuaryArchHeaderPainter(
                                fillColor: archBg,
                                accentLineColor:
                                    goldHairline.withValues(alpha: 0.45),
                              ),
                            ),
                          ),
                          // Quiet theme toggle
                          SafeArea(
                            bottom: false,
                            child: Padding(
                              padding:
                                  const EdgeInsets.only(top: 10, right: 16),
                              child: Align(
                                alignment: Alignment.topRight,
                                child: IconButton(
                                  onPressed: () => context
                                      .read<ThemeProvider>()
                                      .toggleTheme(),
                                  tooltip: isDark ? 'ብርሃን ገጽታ' : 'ጨለማ ገጽታ',
                                  style: IconButton.styleFrom(
                                    backgroundColor:
                                        Colors.white.withValues(alpha: 0.1),
                                    foregroundColor: Colors.white,
                                    fixedSize: const Size(40, 40),
                                  ),
                                  icon: Icon(
                                    isDark
                                        ? Icons.light_mode_outlined
                                        : Icons.dark_mode_outlined,
                                    size: 19,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          // Emblem seated cleanly inside the sanctuary arch
                          Align(
                            alignment: const Alignment(0, 0.25),
                            child: Hero(
                              tag: 'app_logo',
                              child: Container(
                                width: 108,
                                height: 108,
                                padding: const EdgeInsets.all(18),
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Colors.white,
                                  border: Border.all(
                                    color: goldHairline.withValues(alpha: 0.65),
                                    width: 1.5,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(alpha: 0.18),
                                      blurRadius: 24,
                                      offset: const Offset(0, 10),
                                    ),
                                  ],
                                ),
                                child: Image.asset(
                                  'assets/images/logo.png',
                                  fit: BoxFit.contain,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Open, cardless editorial typography zone
                    Expanded(
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 440),
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(28, 32, 28, 32),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Text(
                                  l10n.appName,
                                  style: GoogleFonts.notoSerifEthiopic(
                                    fontSize: 32,
                                    fontWeight: FontWeight.w700,
                                    color: titleColor,
                                    height: 1.25,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  'የነገዋ ቤተ ክርስቲያን ዛሬ ትገነባለች። የሰንበት ትምህርት ቤት አባላት መዝገብ፣ ትምህርት እና የአገልግሎት መድረክ።',
                                  style: GoogleFonts.notoSansEthiopic(
                                    fontSize: 15,
                                    color: bodyColor,
                                    height: 1.65,
                                  ),
                                ),
                                const Spacer(),
                                const SizedBox(height: 28),
                                SizedBox(
                                  height: 54,
                                  child: ElevatedButton(
                                    onPressed: () => context.push('/login'),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: buttonBg,
                                      foregroundColor: buttonFg,
                                      elevation: 0,
                                      shadowColor: Colors.transparent,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                    child: Text(
                                      l10n.loginButton,
                                      style: GoogleFonts.notoSansEthiopic(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 14),
                                Text(
                                  'መለያ ቁጥርዎን ከሰንበት ትምህርት ቤት አስተዳዳሪ ይቀበሉ',
                                  textAlign: TextAlign.center,
                                  style: GoogleFonts.notoSansEthiopic(
                                    fontSize: 12.5,
                                    color: bodyColor.withValues(alpha: 0.78),
                                    height: 1.4,
                                  ),
                                ),
                              ],
                            ),
                          ),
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
    );
  }
}

/// Draws a calm architectural arch curve at the base of the header
/// with a single hairline liturgical gold rule along its rim.
class _SanctuaryArchHeaderPainter extends CustomPainter {
  final Color fillColor;
  final Color accentLineColor;

  _SanctuaryArchHeaderPainter({
    required this.fillColor,
    required this.accentLineColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final fillPaint = Paint()..color = fillColor;
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width, size.height - 44)
      ..quadraticBezierTo(
        size.width * 0.5,
        size.height + 28,
        0,
        size.height - 44,
      )
      ..close();

    canvas.drawPath(path, fillPaint);

    // Single disciplined hairline gold curve along the arch base
    final rimPaint = Paint()
      ..color = accentLineColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    final rimPath = Path()
      ..moveTo(0, size.height - 44)
      ..quadraticBezierTo(
        size.width * 0.5,
        size.height + 28,
        size.width,
        size.height - 44,
      );

    canvas.drawPath(rimPath, rimPaint);
  }

  @override
  bool shouldRepaint(covariant _SanctuaryArchHeaderPainter oldDelegate) =>
      oldDelegate.fillColor != fillColor ||
      oldDelegate.accentLineColor != accentLineColor;
}
