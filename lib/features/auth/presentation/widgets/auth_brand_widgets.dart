import 'package:amde_haymanot_abalat_guday/core/constants/app_colors.dart';
import 'package:amde_haymanot_abalat_guday/core/providers/theme_provider.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax/iconsax.dart';
import 'package:provider/provider.dart';

/// Refined circular brand emblem — zero neon glow, crisp hairline border.
class AuthLogoBadge extends StatelessWidget {
  final double size;
  final bool useHero;

  const AuthLogoBadge({
    super.key,
    this.size = 88,
    this.useHero = true,
  });

  @override
  Widget build(BuildContext context) {
    final badge = Container(
      height: size,
      width: size,
      padding: EdgeInsets.all(size * 0.16),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white,
        border: Border.all(
          color: AppColors.accentColor.withValues(alpha: 0.55),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F172A).withValues(alpha: 0.12),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Image.asset(
        'assets/images/logo.png',
        fit: BoxFit.contain,
      ),
    );

    return useHero ? Hero(tag: 'app_logo', child: badge) : badge;
  }
}

/// Compact Theme toggle control for auth screens (Amharic-only app).
class AuthTopControls extends StatelessWidget {
  final Widget? leading;

  const AuthTopControls({super.key, this.leading});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface = isDark ? AppColors.darkSurface : AppColors.surfaceColor;
    final border = isDark ? AppColors.borderDark : AppColors.borderLight;
    final primary = isDark ? AppColors.darkPrimary : AppColors.primaryColor;

    return Row(
      children: [
        if (leading != null) leading!,
        const Spacer(),
        Container(
          decoration: BoxDecoration(
            color: surface,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: border),
          ),
          child: InkWell(
            onTap: () => context.read<ThemeProvider>().toggleTheme(),
            borderRadius: BorderRadius.circular(10),
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Icon(
                isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
                size: 18,
                color: primary,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Architectural Sanctuary Royal Blue side-panel for desktop/tablet split screens.
class AuthDesktopBrandPanel extends StatelessWidget {
  final String appName;
  final bool showSampleIdCard;

  const AuthDesktopBrandPanel({
    super.key,
    required this.appName,
    this.showSampleIdCard = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF1B4B8A), // Sanctuary Royal Blue
            Color(0xFF123463),
            Color(0xFF0C2242),
          ],
        ),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(painter: _SanctuaryGridPainter()),
          ),
          Padding(
            padding: const EdgeInsets.all(48),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Brand Lockup
                Row(
                  children: [
                    const AuthLogoBadge(size: 48, useHero: false),
                    const SizedBox(width: 14),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          appName,
                          style: GoogleFonts.notoSansEthiopic(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          'የሰንበት ትምህርት ቤት ዲጂታል ፖርታል',
                          style: GoogleFonts.notoSansEthiopic(
                            color: Colors.white70,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const Spacer(),

                // Editorial Headline & Gold Rule
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: AppColors.accentColor.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(
                      color: AppColors.accentColor.withValues(alpha: 0.4),
                    ),
                  ),
                  child: Text(
                    'የአባላት መግቢያ ፖርታል',
                    style: GoogleFonts.notoSansEthiopic(
                      color: const Color(0xFFE8C87A),
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  'የነገዋ ቤተ ክርስቲያን\nዛሬ ትገነባለች።',
                  style: GoogleFonts.notoSansEthiopic(
                    color: Colors.white,
                    fontSize: 34,
                    fontWeight: FontWeight.w700,
                    height: 1.28,
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  'የአባላት መዝገብ፣ የመገኘት ቁጥጥር፣ መንፈሳዊ ትምህርት እና የቤተ መጻሕፍት አገልግሎቶች በአንድ ዘመናዊ ሥርዓት።',
                  style: GoogleFonts.notoSansEthiopic(
                    color: Colors.white.withValues(alpha: 0.78),
                    fontSize: 14.5,
                    height: 1.6,
                  ),
                ),
                const SizedBox(height: 32),

                if (showSampleIdCard)
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.14),
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color:
                                AppColors.accentColor.withValues(alpha: 0.18),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(
                            Iconsax.personalcard,
                            color: Color(0xFFE8C87A),
                            size: 22,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'የአባል መለያ ቁጥር ምሳሌ',
                                style: GoogleFonts.notoSansEthiopic(
                                  color: Colors.white70,
                                  fontSize: 12,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'AMDE/0001/19',
                                style: GoogleFonts.jetBrainsMono(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 0.8,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                const Spacer(),

                Text(
                  'አቅሌስያ — የሰንበት ትምህርት ቤት ሥርዓት',
                  style: GoogleFonts.notoSansEthiopic(
                    color: Colors.white.withValues(alpha: 0.5),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Subtle architectural geometric grid watermark for the Royal Blue hero surface.
class _SanctuaryGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.045)
      ..strokeWidth = 1;

    const spacing = 44.0;
    for (double x = 0; x < size.width; x += spacing) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y < size.height; y += spacing) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }

    // Subtle concentric sanctuary arch arcs in the top-right corner
    final arcPaint = Paint()
      ..color = const Color(0xFFC89B3C).withValues(alpha: 0.1)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    final center = Offset(size.width * 0.92, size.height * 0.12);
    canvas.drawCircle(center, 120, arcPaint);
    canvas.drawCircle(center, 190, arcPaint);
    canvas.drawCircle(center, 260, arcPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
