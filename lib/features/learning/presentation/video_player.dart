import 'package:amde_haymanot_abalat_guday/core/constants/app_colors.dart';
import 'package:amde_haymanot_abalat_guday/core/providers/theme_provider.dart';
import 'package:amde_haymanot_abalat_guday/features/learning/data/learning_service.dart';
import 'package:amde_haymanot_abalat_guday/features/learning/presentation/learning_screen.dart';
import 'package:amde_haymanot_abalat_guday/l10n/app_localizations.dart';
import 'package:amde_haymanot_abalat_guday/shared/models/etcalendar.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';

class VideoPlayerScreen extends StatefulWidget {
  final LearningContent content;

  const VideoPlayerScreen({super.key, required this.content});

  @override
  State<VideoPlayerScreen> createState() => _VideoPlayerScreenState();
}

class _VideoPlayerScreenState extends State<VideoPlayerScreen> {
  YoutubePlayerController? _controller;
  bool _useFallback = false;
  late bool _isBookmarked;

  @override
  void initState() {
    super.initState();
    _isBookmarked = widget.content.isBookmarked;

    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.linux) {
      _useFallback = true;
      return;
    }
    _initializeController();
  }

  void _initializeController() {
    final contentId = widget.content.content;
    String? videoId;

    try {
      if (contentId.contains('youtube.com') || contentId.contains('youtu.be')) {
        final uri = Uri.tryParse(contentId);
        if (uri != null) {
          if (uri.host == 'youtu.be' && uri.pathSegments.isNotEmpty) {
            videoId = uri.pathSegments.first;
          } else if (uri.host.contains('youtube.com')) {
            videoId = uri.queryParameters['v'] ??
                (uri.pathSegments.isNotEmpty ? uri.pathSegments.last : null);
          }
        }
      }
    } catch (_) {}

    videoId ??= contentId;

    _controller = YoutubePlayerController.fromVideoId(
      videoId: videoId,
      autoPlay: true,
      params: const YoutubePlayerParams(
        showControls: true,
        showFullscreenButton: true,
        mute: false,
      ),
    );
  }

  String _resolveYoutubeUrl() {
    final contentId = widget.content.content.trim();
    if (contentId.startsWith('http')) return contentId;
    return 'https://www.youtube.com/watch?v=$contentId';
  }

  Future<void> _launchYoutubeUrl() async {
    final uri = Uri.tryParse(_resolveYoutubeUrl());
    if (uri != null && await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  Future<void> _toggleBookmark() async {
    final prev = _isBookmarked;
    setState(() {
      _isBookmarked = !prev;
      widget.content.isBookmarked = _isBookmarked;
    });
    final res = await LearningService.toggleBookmark(widget.content.id);
    if (res['success'] != true && mounted) {
      setState(() {
        _isBookmarked = prev;
        widget.content.isBookmarked = prev;
      });
    }
  }

  void _shareVideo() {
    SharePlus.instance.share(
      ShareParams(
        text: '${widget.content.title}\n${_resolveYoutubeUrl()}',
        subject: widget.content.title,
      ),
    );
  }

  @override
  void dispose() {
    _controller?.close();
    super.dispose();
  }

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
    final textPrimary =
        isDark ? AppColors.textDarkPrimary : AppColors.textPrimary;

    final appBar = AppBar(
      backgroundColor: bgColor,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      leading: Padding(
        padding: const EdgeInsets.all(8),
        child: IconButton(
          style: IconButton.styleFrom(
            backgroundColor: surface,
            side: BorderSide(color: border),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(11),
            ),
          ),
          icon: Icon(Icons.arrow_back_rounded, size: 20, color: textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      title: Text(
        widget.content.title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: GoogleFonts.notoSerifEthiopic(
          fontSize: 17,
          fontWeight: FontWeight.w700,
          color: textPrimary,
        ),
      ),
      centerTitle: false,
    );

    if (_useFallback) {
      return Scaffold(
        backgroundColor: bgColor,
        appBar: appBar,
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(18, 10, 18, 40),
              physics: const BouncingScrollPhysics(),
              children: [
                _buildFallbackPlayer(
                  l10n,
                  isDark,
                  surface,
                  border,
                  primary,
                  onPrimary,
                ),
                const SizedBox(height: 20),
                _buildContentDetails(l10n, isDark),
              ],
            ),
          ),
        ),
      );
    }

    return YoutubePlayerScaffold(
      controller: _controller!,
      aspectRatio: 16 / 9,
      builder: (context, player) => Scaffold(
        backgroundColor: bgColor,
        appBar: appBar,
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: ListView(
              padding: const EdgeInsets.only(bottom: 40),
              physics: const BouncingScrollPhysics(),
              children: [
                player,
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 20, 18, 0),
                  child: _buildContentDetails(l10n, isDark),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFallbackPlayer(
    AppLocalizations l10n,
    bool isDark,
    Color surface,
    Color border,
    Color primary,
    Color onPrimary,
  ) {
    final infoColor = isDark ? AppColors.infoDark : AppColors.infoLight;
    final hasImage = widget.content.imageUrl.trim().isNotEmpty;

    return Column(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Stack(
            alignment: Alignment.center,
            children: [
              AspectRatio(
                aspectRatio: 16 / 9,
                child: hasImage
                    ? CachedNetworkImage(
                        imageUrl: widget.content.imageUrl,
                        fit: BoxFit.cover,
                        errorWidget: (_, __, ___) => Container(
                          color: isDark
                              ? AppColors.darkSurface2
                              : AppColors.primaryDeep,
                        ),
                      )
                    : Container(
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
              ),
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.35),
                  ),
                ),
              ),
              InkWell(
                onTap: _launchYoutubeUrl,
                borderRadius: BorderRadius.circular(99),
                child: Container(
                  width: 68,
                  height: 68,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: primary,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.35),
                        blurRadius: 16,
                      ),
                    ],
                  ),
                  child: Icon(
                    Icons.play_arrow_rounded,
                    size: 38,
                    color: onPrimary,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        SizedBox(
          width: double.infinity,
          height: 50,
          child: ElevatedButton.icon(
            onPressed: _launchYoutubeUrl,
            icon: const Icon(Icons.play_circle_outline_rounded, size: 22),
            label: Text(
              l10n.videoWatchOnYoutube,
              style: GoogleFonts.notoSansEthiopic(
                fontWeight: FontWeight.w700,
                fontSize: 14.5,
              ),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: primary,
              foregroundColor: onPrimary,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: infoColor.withValues(alpha: isDark ? 0.14 : 0.08),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: infoColor.withValues(alpha: 0.22)),
          ),
          child: Row(
            children: [
              Icon(Icons.info_outline_rounded, color: infoColor, size: 18),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  l10n.videoDesktopNote,
                  style: GoogleFonts.notoSansEthiopic(
                    fontSize: 12,
                    color: infoColor,
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildContentDetails(AppLocalizations l10n, bool isDark) {
    final surface = isDark ? AppColors.darkSurface : AppColors.surfaceColor;
    final border = isDark ? AppColors.darkBorder : AppColors.borderColor;
    final primary = isDark ? AppColors.darkPrimary : AppColors.primaryColor;
    final primarySoft =
        isDark ? AppColors.darkPrimarySoft : AppColors.primarySoft;
    final onPrimary = isDark ? AppColors.darkOnPrimary : AppColors.onPrimary;
    final textPrimary =
        isDark ? AppColors.textDarkPrimary : AppColors.textPrimary;
    final textSecondary =
        isDark ? AppColors.textDarkSecondary : AppColors.textSecondary;
    final gold = isDark ? AppColors.accentDark : AppColors.accentColor;

    final authorName = widget.content.author.trim().isNotEmpty
        ? widget.content.author.trim()
        : 'የትምህርት ክፍል';
    final authorInitial = authorName.characters.first.toUpperCase();
    final categoryLabel = widget.content.category.trim().isEmpty
        ? l10n.learningCategoryGeneral
        : widget.content.category.trim();

    String dateLabel;
    try {
      dateLabel =
          EthiopianDate.fromGregorian(widget.content.publishDate).toString();
    } catch (_) {
      final d = widget.content.publishDate;
      dateLabel =
          '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 240),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: primarySoft,
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Text(
                  categoryLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.notoSansEthiopic(
                    color: primary,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            if (widget.content.duration.isNotEmpty &&
                widget.content.duration != 'N/A')
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: surface,
                  borderRadius: BorderRadius.circular(99),
                  border: Border.all(color: border),
                ),
                child: Text(
                  widget.content.duration,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: textSecondary,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          widget.content.title,
          style: GoogleFonts.notoSerifEthiopic(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: textPrimary,
            height: 1.3,
          ),
        ),
        const SizedBox(height: 16),

        // Author Card
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: border),
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: 21,
                backgroundColor: primary,
                child: Text(
                  authorInitial,
                  style: GoogleFonts.notoSerifEthiopic(
                    fontWeight: FontWeight.w700,
                    color: onPrimary,
                    fontSize: 17,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      authorName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.notoSansEthiopic(
                        fontWeight: FontWeight.w700,
                        fontSize: 14.5,
                        color: textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      dateLabel,
                      style: GoogleFonts.notoSansEthiopic(
                        color: textSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),

        Text(
          l10n.videoDescription,
          style: GoogleFonts.notoSerifEthiopic(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: textPrimary,
          ),
        ),
        const SizedBox(height: 10),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: border),
          ),
          child: SelectableText(
            widget.content.description.trim().isNotEmpty
                ? widget.content.description
                : 'ዝርዝር መግለጫ አልተጨመረም።',
            style: GoogleFonts.notoSansEthiopic(
              fontSize: 14.5,
              height: 1.7,
              color: textPrimary,
            ),
          ),
        ),
        const SizedBox(height: 20),

        // Share & Save Action Row
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _shareVideo,
                icon: Icon(Icons.share_rounded, size: 18, color: textPrimary),
                label: Text(
                  l10n.shareButton,
                  style: GoogleFonts.notoSansEthiopic(
                    fontWeight: FontWeight.w600,
                    color: textPrimary,
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  backgroundColor: surface,
                  side: BorderSide(color: border),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton.icon(
                onPressed: _toggleBookmark,
                icon: Icon(
                  _isBookmarked
                      ? Icons.bookmark_rounded
                      : Icons.bookmark_border_rounded,
                  size: 19,
                  color: _isBookmarked ? gold : onPrimary,
                ),
                label: Text(
                  _isBookmarked ? 'ተቀምጧል' : l10n.saveButton,
                  style: GoogleFonts.notoSansEthiopic(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  backgroundColor: _isBookmarked ? surface : primary,
                  foregroundColor: _isBookmarked ? textPrimary : onPrimary,
                  side: _isBookmarked ? BorderSide(color: gold) : null,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
