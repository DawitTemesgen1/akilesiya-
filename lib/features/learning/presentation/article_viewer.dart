import 'package:amde_haymanot_abalat_guday/core/constants/app_colors.dart';
import 'package:amde_haymanot_abalat_guday/core/providers/theme_provider.dart';
import 'package:amde_haymanot_abalat_guday/features/learning/presentation/learning_screen.dart';
import 'package:amde_haymanot_abalat_guday/l10n/app_localizations.dart';
import 'package:amde_haymanot_abalat_guday/shared/models/etcalendar.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

class ArticleViewerScreen extends StatelessWidget {
  final LearningContent content;

  const ArticleViewerScreen({super.key, required this.content});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = context.watch<ThemeProvider>().isDarkMode(context);

    final bgColor =
        isDark ? AppColors.darkBackground : AppColors.backgroundColor;
    final surface = isDark ? AppColors.darkSurface : AppColors.surfaceColor;
    final border = isDark ? AppColors.darkBorder : AppColors.borderColor;
    final primary = isDark ? AppColors.darkPrimary : AppColors.primaryColor;
    final onPrimary = isDark ? AppColors.darkOnPrimary : AppColors.onPrimary;
    final primarySoft =
        isDark ? AppColors.darkPrimarySoft : AppColors.primarySoft;
    final infoColor = isDark ? AppColors.infoDark : AppColors.infoLight;
    final textPrimary =
        isDark ? AppColors.textDarkPrimary : AppColors.textPrimary;
    final textSecondary =
        isDark ? AppColors.textDarkSecondary : AppColors.textSecondary;

    final heroTag = 'articleImage-${content.id}-${content.imageUrl}';
    final authorName =
        content.author.trim().isNotEmpty ? content.author.trim() : 'የትምህርት ክፍል';
    final authorInitial = authorName.characters.first.toUpperCase();

    String dateText;
    try {
      dateText = EthiopianDate.fromGregorian(content.publishDate).toString();
    } catch (_) {
      final d = content.publishDate;
      dateText =
          '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
    }

    return Scaffold(
      backgroundColor: bgColor,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverAppBar(
            expandedHeight: content.imageUrl.isNotEmpty ? 260.0 : 120.0,
            pinned: true,
            stretch: true,
            backgroundColor: isDark ? AppColors.darkSurface : AppColors.primaryColor,
            foregroundColor: Colors.white,
            elevation: 0,
            leading: Padding(
              padding: const EdgeInsets.all(8),
              child: IconButton(
                style: IconButton.styleFrom(
                  backgroundColor: Colors.black.withValues(alpha: 0.35),
                  foregroundColor: Colors.white,
                ),
                icon: const Icon(Icons.arrow_back_rounded, size: 20),
                onPressed: () => Navigator.pop(context),
              ),
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: IconButton(
                  style: IconButton.styleFrom(
                    backgroundColor: Colors.black.withValues(alpha: 0.35),
                    foregroundColor: Colors.white,
                  ),
                  icon: Icon(
                    content.isBookmarked
                        ? Icons.bookmark_rounded
                        : Icons.bookmark_border_rounded,
                    size: 20,
                  ),
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          l10n.learningBookmarked,
                          style: GoogleFonts.notoSansEthiopic(),
                        ),
                        behavior: SnackBarBehavior.floating,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(width: 8),
            ],
            flexibleSpace: FlexibleSpaceBar(
              stretchModes: const [
                StretchMode.zoomBackground,
                StretchMode.blurBackground,
              ],
              background: Hero(
                tag: heroTag,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    if (content.imageUrl.isNotEmpty)
                      CachedNetworkImage(
                        imageUrl: content.imageUrl,
                        fit: BoxFit.cover,
                        placeholder: (_, __) => Container(
                          color: isDark
                              ? AppColors.darkSurface2
                              : AppColors.primaryDeep,
                        ),
                        errorWidget: (_, __, ___) => Container(
                          color: isDark
                              ? AppColors.darkSurface2
                              : AppColors.primaryDeep,
                          alignment: Alignment.center,
                          child: const Icon(
                            Icons.menu_book_rounded,
                            size: 40,
                            color: Colors.white54,
                          ),
                        ),
                      )
                    else
                      Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: isDark
                                ? [AppColors.darkSurface2, AppColors.darkSurface]
                                : [AppColors.primaryColor, AppColors.primaryDeep],
                          ),
                        ),
                      ),
                    const DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.bottomCenter,
                          end: Alignment.topCenter,
                          colors: [
                            Colors.black87,
                            Colors.transparent,
                            Colors.black45,
                          ],
                          stops: [0.0, 0.48, 1.0],
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: 18,
                      left: 20,
                      right: 20,
                      child: Text(
                        content.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.notoSerifEthiopic(
                          fontWeight: FontWeight.w700,
                          fontSize: 22,
                          color: Colors.white,
                          height: 1.25,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 680),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 48),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Author & Date Card
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: surface,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: border),
                        ),
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 22,
                              backgroundColor: primary,
                              child: Text(
                                authorInitial,
                                style: GoogleFonts.notoSerifEthiopic(
                                  fontWeight: FontWeight.w700,
                                  color: onPrimary,
                                  fontSize: 18,
                                ),
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    authorName,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: GoogleFonts.notoSansEthiopic(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 15,
                                      color: textPrimary,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.calendar_today_rounded,
                                        size: 13,
                                        color: textSecondary,
                                      ),
                                      const SizedBox(width: 6),
                                      Expanded(
                                        child: Text(
                                          dateText,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: GoogleFonts.notoSansEthiopic(
                                            color: textSecondary,
                                            fontSize: 12.5,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Safe wrapping metadata chips (never overflows on long categories)
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          _buildInfoChip(
                            label: content.category.trim().isEmpty
                                ? l10n.learningCategoryGeneral
                                : content.category.trim(),
                            fg: primary,
                            bg: primarySoft,
                            borderColor: border,
                          ),
                          _buildInfoChip(
                            label: _getLocalizedDifficulty(
                              content.difficulty,
                              l10n,
                            ),
                            fg: infoColor,
                            bg: infoColor.withValues(
                              alpha: isDark ? 0.16 : 0.11,
                            ),
                            borderColor: infoColor.withValues(alpha: 0.25),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),

                      // Markdown Body styled for both Light & Dark themes
                      MarkdownBody(
                        data: content.content,
                        selectable: true,
                        styleSheet:
                            MarkdownStyleSheet.fromTheme(Theme.of(context))
                                .copyWith(
                          p: GoogleFonts.notoSansEthiopic(
                            fontSize: 16,
                            height: 1.75,
                            color: textPrimary,
                          ),
                          h1: GoogleFonts.notoSerifEthiopic(
                            fontSize: 24,
                            fontWeight: FontWeight.w700,
                            height: 1.35,
                            color: textPrimary,
                          ),
                          h2: GoogleFonts.notoSerifEthiopic(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            height: 1.35,
                            color: textPrimary,
                          ),
                          h3: GoogleFonts.notoSansEthiopic(
                            fontSize: 17.5,
                            fontWeight: FontWeight.w700,
                            height: 1.4,
                            color: textPrimary,
                          ),
                          listBullet: GoogleFonts.notoSansEthiopic(
                            color: primary,
                          ),
                          blockquote: GoogleFonts.notoSansEthiopic(
                            fontSize: 15,
                            fontStyle: FontStyle.italic,
                            color: textSecondary,
                          ),
                          blockquoteDecoration: BoxDecoration(
                            color: surface,
                            borderRadius: BorderRadius.circular(10),
                            border: Border(
                              left: BorderSide(width: 4, color: primary),
                            ),
                          ),
                          code: TextStyle(
                            fontFamily: 'monospace',
                            backgroundColor: surface,
                            fontSize: 13.5,
                            color: primary,
                          ),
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

  Widget _buildInfoChip({
    required String label,
    required Color fg,
    required Color bg,
    required Color borderColor,
  }) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 260),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(99),
          border: Border.all(color: borderColor),
        ),
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: GoogleFonts.notoSansEthiopic(
            color: fg,
            fontSize: 11.5,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  String _getLocalizedDifficulty(String difficulty, AppLocalizations l10n) {
    switch (difficulty.toLowerCase()) {
      case 'beginner':
        return l10n.learningDifficultyBeginner;
      case 'intermediate':
        return l10n.learningDifficultyIntermediate;
      case 'advanced':
        return l10n.learningDifficultyAdvanced;
      default:
        return difficulty;
    }
  }
}
