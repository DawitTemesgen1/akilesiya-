import 'package:amde_haymanot_abalat_guday/core/constants/app_colors.dart';
import 'package:amde_haymanot_abalat_guday/core/providers/theme_provider.dart';
import 'package:amde_haymanot_abalat_guday/features/profile/presentation/social_media_links_screen.dart';
import 'package:amde_haymanot_abalat_guday/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

class AboutUsScreen extends StatelessWidget {
  const AboutUsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = context.watch<ThemeProvider>().isDarkMode(context);

    final bgColor =
        isDark ? AppColors.darkBackground : AppColors.backgroundColor;
    final surface = isDark ? AppColors.darkSurface : AppColors.surfaceColor;
    final border = isDark ? AppColors.darkBorder : AppColors.borderColor;
    final primary = isDark ? AppColors.darkPrimary : AppColors.primaryColor;
    final primarySoft =
        isDark ? AppColors.darkPrimarySoft : AppColors.primarySoft;
    final textPrimary =
        isDark ? AppColors.textDarkPrimary : AppColors.textPrimary;
    final textSecondary =
        isDark ? AppColors.textDarkSecondary : AppColors.textSecondary;
    final gold = isDark ? AppColors.accentDark : AppColors.accentColor;

    final heroTop = isDark ? AppColors.darkSurface2 : AppColors.primaryColor;
    final heroBottom = isDark ? AppColors.darkSurface : AppColors.primaryDeep;

    final values = [
      (
        icon: Icons.favorite_outline_rounded,
        title: l10n.aboutUsValueFaithTitle,
        desc: l10n.aboutUsValueFaithDesc,
        color: isDark ? AppColors.dangerDark : AppColors.dangerLight,
      ),
      (
        icon: Icons.groups_outlined,
        title: l10n.aboutUsValueLoveTitle,
        desc: l10n.aboutUsValueLoveDesc,
        color: isDark ? AppColors.successDark : AppColors.successLight,
      ),
      (
        icon: Icons.menu_book_rounded,
        title: l10n.aboutUsValueEducationTitle,
        desc: l10n.aboutUsValueEducationDesc,
        color: isDark ? AppColors.warningDark : AppColors.warningLight,
      ),
      (
        icon: Icons.volunteer_activism_outlined,
        title: l10n.aboutUsValueServiceTitle,
        desc: l10n.aboutUsValueServiceDesc,
        color: isDark ? AppColors.infoDark : AppColors.infoLight,
      ),
    ];

    return Scaffold(
      backgroundColor: bgColor,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverAppBar(
            expandedHeight: 250,
            pinned: true,
            backgroundColor: heroTop,
            foregroundColor: Colors.white,
            elevation: 0,
            leading: Padding(
              padding: const EdgeInsets.all(8),
              child: IconButton(
                style: IconButton.styleFrom(
                  backgroundColor: Colors.black.withValues(alpha: 0.28),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(11),
                  ),
                ),
                icon: const Icon(Icons.arrow_back_rounded, size: 20),
                onPressed: () => Navigator.pop(context),
              ),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [heroTop, heroBottom],
                  ),
                ),
                child: SafeArea(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SizedBox(height: 16),
                      Container(
                        width: 78,
                        height: 78,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white,
                          border: Border.all(
                            color: gold.withValues(alpha: 0.8),
                            width: 2,
                          ),
                        ),
                        child: Image.asset(
                          'assets/images/logo.png',
                          fit: BoxFit.contain,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        l10n.appName,
                        style: GoogleFonts.notoSerifEthiopic(
                          fontSize: 30,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        l10n.aboutUsAppSubTitle,
                        textAlign: TextAlign.center,
                        style: GoogleFonts.notoSansEthiopic(
                          fontSize: 13,
                          color: Colors.white.withValues(alpha: 0.78),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 680),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 26, 20, 44),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Vision Section
                      Center(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: primarySoft,
                            borderRadius: BorderRadius.circular(99),
                          ),
                          child: Text(
                            l10n.aboutUsVisionTitle,
                            style: GoogleFonts.notoSansEthiopic(
                              color: primary,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        l10n.aboutUsVisionSubTitle,
                        textAlign: TextAlign.center,
                        style: GoogleFonts.notoSerifEthiopic(
                          fontSize: 21,
                          fontWeight: FontWeight.w700,
                          color: textPrimary,
                          height: 1.35,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        l10n.aboutUsVisionDescription,
                        textAlign: TextAlign.center,
                        style: GoogleFonts.notoSansEthiopic(
                          fontSize: 14.5,
                          height: 1.7,
                          color: textSecondary,
                        ),
                      ),
                      const SizedBox(height: 28),

                      // Story Card
                      Container(
                        padding: const EdgeInsets.all(22),
                        decoration: BoxDecoration(
                          color: surface,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: border),
                        ),
                        child: Column(
                          children: [
                            Container(
                              width: 46,
                              height: 46,
                              decoration: BoxDecoration(
                                color: gold.withValues(
                                  alpha: isDark ? 0.18 : 0.12,
                                ),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.auto_stories_rounded,
                                color: gold,
                                size: 22,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              l10n.aboutUsStoryTitle,
                              style: GoogleFonts.notoSerifEthiopic(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                color: textPrimary,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              l10n.aboutUsStoryDescription,
                              textAlign: TextAlign.center,
                              style: GoogleFonts.notoSansEthiopic(
                                fontSize: 14,
                                height: 1.7,
                                color: textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 28),

                      // Core Values
                      Text(
                        l10n.aboutUsValuesTitle,
                        textAlign: TextAlign.center,
                        style: GoogleFonts.notoSerifEthiopic(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: textPrimary,
                        ),
                      ),
                      const SizedBox(height: 14),
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final cols = constraints.maxWidth > 540 ? 2 : 1;
                          final itemWidth = cols == 2
                              ? (constraints.maxWidth - 12) / 2
                              : constraints.maxWidth;
                          return Wrap(
                            spacing: 12,
                            runSpacing: 12,
                            children: values
                                .map(
                                  (v) => SizedBox(
                                    width: itemWidth,
                                    child: Container(
                                      padding: const EdgeInsets.all(16),
                                      decoration: BoxDecoration(
                                        color: surface,
                                        borderRadius: BorderRadius.circular(16),
                                        border: Border.all(color: border),
                                      ),
                                      child: Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Container(
                                            width: 40,
                                            height: 40,
                                            decoration: BoxDecoration(
                                              color: v.color.withValues(
                                                alpha: isDark ? 0.16 : 0.11,
                                              ),
                                              borderRadius:
                                                  BorderRadius.circular(11),
                                            ),
                                            child: Icon(
                                              v.icon,
                                              color: v.color,
                                              size: 20,
                                            ),
                                          ),
                                          const SizedBox(width: 12),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  v.title,
                                                  style: GoogleFonts
                                                      .notoSansEthiopic(
                                                    fontSize: 14.5,
                                                    fontWeight: FontWeight.w700,
                                                    color: textPrimary,
                                                  ),
                                                ),
                                                const SizedBox(height: 4),
                                                Text(
                                                  v.desc,
                                                  style: GoogleFonts
                                                      .notoSansEthiopic(
                                                    fontSize: 12.5,
                                                    height: 1.5,
                                                    color: textSecondary,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                )
                                .toList(),
                          );
                        },
                      ),
                      const SizedBox(height: 28),

                      // Developer / Digital Ministry Card
                      Container(
                        padding: const EdgeInsets.all(22),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [heroTop, heroBottom],
                          ),
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: isDark
                                ? AppColors.darkBorder
                                : Colors.white.withValues(alpha: 0.12),
                          ),
                        ),
                        child: Column(
                          children: [
                            const Icon(
                              Icons.code_rounded,
                              size: 32,
                              color: Colors.white,
                            ),
                            const SizedBox(height: 10),
                            Text(
                              l10n.aboutUsBuiltByTitle,
                              textAlign: TextAlign.center,
                              style: GoogleFonts.notoSerifEthiopic(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              l10n.aboutUsBuiltByDesc,
                              textAlign: TextAlign.center,
                              style: GoogleFonts.notoSansEthiopic(
                                fontSize: 13.5,
                                color: Colors.white.withValues(alpha: 0.8),
                                height: 1.6,
                              ),
                            ),
                            const SizedBox(height: 16),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(99),
                              ),
                              child: Text(
                                l10n.aboutUsDigitalName,
                                style: GoogleFonts.notoSansEthiopic(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 30),

                      // Community & Social Links
                      Text(
                        l10n.aboutUsJoinCommunity,
                        textAlign: TextAlign.center,
                        style: GoogleFonts.notoSerifEthiopic(
                          fontSize: 19,
                          fontWeight: FontWeight.w700,
                          color: textPrimary,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        l10n.aboutUsStayConnected,
                        textAlign: TextAlign.center,
                        style: GoogleFonts.notoSansEthiopic(
                          fontSize: 13.5,
                          color: textSecondary,
                        ),
                      ),
                      const SizedBox(height: 18),
                      const SocialMediaUrl(),
                      const SizedBox(height: 20),
                      Text(
                        l10n.aboutUsLocation,
                        textAlign: TextAlign.center,
                        style: GoogleFonts.notoSansEthiopic(
                          fontSize: 12,
                          color: textSecondary,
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
    );
  }
}
