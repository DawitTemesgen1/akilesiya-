import 'package:amde_haymanot_abalat_guday/core/constants/app_colors.dart';
import 'package:amde_haymanot_abalat_guday/core/network/api_service.dart';
import 'package:amde_haymanot_abalat_guday/core/providers/theme_provider.dart';
import 'package:amde_haymanot_abalat_guday/core/providers/user_provider.dart';
import 'package:amde_haymanot_abalat_guday/features/home/presentation/home_screen.dart';
import 'package:amde_haymanot_abalat_guday/features/learning/data/learning_service.dart';
import 'package:amde_haymanot_abalat_guday/features/learning/presentation/article_viewer.dart';
import 'package:amde_haymanot_abalat_guday/features/learning/presentation/learning_admin_screen.dart';
import 'package:amde_haymanot_abalat_guday/features/learning/presentation/video_player.dart';
import 'package:amde_haymanot_abalat_guday/shared/models/comment.dart';
import 'package:amde_haymanot_abalat_guday/shared/models/etcalendar.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

// ── MODEL (Shared with ArticleViewerScreen & VideoPlayerScreen) ─────────────

class LearningContent {
  final String id;
  final String title;
  final String author;
  final String? authorAvatar;
  final DateTime publishDate;
  final String description;
  final String type;
  final String imageUrl;
  final String content;
  final String duration;
  final String category;
  final String difficulty;
  int likes;
  bool isLiked;
  bool isBookmarked;
  int commentCount;

  LearningContent({
    required this.id,
    required this.title,
    required this.author,
    this.authorAvatar,
    required this.publishDate,
    required this.description,
    required this.type,
    required this.imageUrl,
    required this.content,
    required this.duration,
    required this.category,
    required this.difficulty,
    this.likes = 0,
    this.isLiked = false,
    this.isBookmarked = false,
    this.commentCount = 0,
  });

  static DateTime _parseDate(dynamic dateString) {
    if (dateString == null || dateString is! String) return DateTime.now();
    try {
      return DateTime.parse(dateString);
    } catch (_) {
      return DateTime.now();
    }
  }

  factory LearningContent.fromJson(Map<String, dynamic> json) {
    return LearningContent(
      id: json['id']?.toString() ?? UniqueKey().toString(),
      title: (json['title'] ?? '').toString(),
      author: (json['author'] ?? '').toString(),
      authorAvatar: ApiService.getImageUrl(json['authorAvatar']?.toString()),
      publishDate: _parseDate(json['publishDate']),
      description: (json['description'] ?? '').toString(),
      type: (json['type'] ?? 'article').toString().toLowerCase(),
      imageUrl: ApiService.getImageUrl((json['imageUrl'] ?? '').toString()),
      content: (json['content'] ?? '').toString(),
      duration: (json['duration'] ?? '').toString(),
      category: (json['category'] ?? '').toString(),
      difficulty: (json['difficulty'] ?? 'መደበኛ').toString(),
      likes: (json['likes'] as num?)?.toInt() ?? 0,
      isLiked: json['isLiked'] == 1 || json['isLiked'] == true,
      isBookmarked: json['isBookmarked'] == 1 || json['isBookmarked'] == true,
      commentCount: (json['commentCount'] as num?)?.toInt() ?? 0,
    );
  }
}

enum _LearningFilter { all, article, video, bookmarked }

// ── LEARNING SCREEN (Featured Study Banner + Editorial Library Rows) ────────

class LearningScreen extends StatefulWidget {
  const LearningScreen({super.key});

  @override
  State<LearningScreen> createState() => _LearningScreenState();
}

class _LearningScreenState extends State<LearningScreen> {
  final TextEditingController _searchController = TextEditingController();
  List<LearningContent> _contentList = [];
  bool _isLoading = true;
  String? _error;
  String _searchQuery = '';
  _LearningFilter _filter = _LearningFilter.all;

  @override
  void initState() {
    super.initState();
    _fetchLearningContent();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _fetchLearningContent() async {
    if (!mounted) return;
    setState(() {
      _isLoading = true;
      _error = null;
    });

    final result = await LearningService.getLearningContent();
    if (!mounted) return;

    if (result['success'] == true && result['data'] is List) {
      final Map<String, LearningContent> uniqueMap = {};
      for (final item in result['data'] as List) {
        if (item is Map<String, dynamic>) {
          final parsed = LearningContent.fromJson(item);
          uniqueMap.putIfAbsent(parsed.id, () => parsed);
        }
      }
      setState(() {
        _contentList = uniqueMap.values.toList();
        _isLoading = false;
      });
    } else {
      setState(() {
        _error = result['message']?.toString() ??
            'የትምህርት መረጃዎችን መጫን አልተቻለም።';
        _isLoading = false;
      });
    }
  }

  List<LearningContent> get _filteredItems {
    return _contentList.where((item) {
      switch (_filter) {
        case _LearningFilter.article:
          if (item.type == 'video') return false;
        case _LearningFilter.video:
          if (item.type != 'video') return false;
        case _LearningFilter.bookmarked:
          if (!item.isBookmarked) return false;
        case _LearningFilter.all:
          break;
      }
      if (_searchQuery.trim().isEmpty) return true;
      final q = _searchQuery.trim().toLowerCase();
      return item.title.toLowerCase().contains(q) ||
          item.description.toLowerCase().contains(q) ||
          item.author.toLowerCase().contains(q) ||
          item.category.toLowerCase().contains(q);
    }).toList();
  }

  void _openContent(LearningContent item) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => item.type == 'video'
            ? VideoPlayerScreen(content: item)
            : ArticleViewerScreen(content: item),
      ),
    );
  }

  void _showComments(LearningContent item) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _LearningCommentsSheet(
        content: item,
        onCountChanged: (count) => setState(() => item.commentCount = count),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    final userProvider = context.watch<UserProvider>();
    final isDark = themeProvider.isDarkMode(context);

    final bgColor =
        isDark ? AppColors.darkBackground : AppColors.backgroundColor;
    final surface = isDark ? AppColors.darkSurface : AppColors.surfaceColor;
    final border = isDark ? AppColors.darkBorder : AppColors.borderColor;
    final primary = isDark ? AppColors.darkPrimary : AppColors.primaryColor;
    final primarySoft =
        isDark ? AppColors.darkPrimarySoft : AppColors.primarySoft;
    final onPrimary =
        isDark ? AppColors.darkOnPrimary : AppColors.onPrimary;
    final textPrimary =
        isDark ? AppColors.textDarkPrimary : AppColors.textPrimary;
    final textSecondary =
        isDark ? AppColors.textDarkSecondary : AppColors.textSecondary;

    final canManage = userProvider.roles.contains('superior_admin') ||
        userProvider.roles.contains('learning_admin');
    final items = _filteredItems;
    final showFeatured =
        items.isNotEmpty && _searchQuery.isEmpty && _filter == _LearningFilter.all;
    final featured = showFeatured ? items.first : null;
    final listItems = showFeatured ? items.sublist(1) : items;

    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _fetchLearningContent,
          color: primary,
          backgroundColor: surface,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 680),
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  // 1. Minimal Editorial Top Bar
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(18, 12, 18, 0),
                      child: Row(
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(right: 10),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(11),
                              onTap: () => HomeScreen.openDrawer(context),
                              child: Container(
                                width: 38,
                                height: 38,
                                decoration: BoxDecoration(
                                  color: surface,
                                  borderRadius: BorderRadius.circular(11),
                                  border: Border.all(color: border),
                                ),
                                child: Icon(
                                  Icons.menu_rounded,
                                  size: 20,
                                  color: textPrimary,
                                ),
                              ),
                            ),
                          ),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'የትምህርት ማዕከል',
                                  style: GoogleFonts.notoSerifEthiopic(
                                    fontSize: 21,
                                    fontWeight: FontWeight.w700,
                                    color: textPrimary,
                                    height: 1.2,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${_contentList.length} ትምህርቶች · ጽሑፎች እና ቪዲዮዎች',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.notoSansEthiopic(
                                    fontSize: 11.5,
                                    color: textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (canManage) ...[
                            const SizedBox(width: 8),
                            InkWell(
                              borderRadius: BorderRadius.circular(11),
                              onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => LearningAdminHubScreen(
                                    onDataChanged: _fetchLearningContent,
                                  ),
                                ),
                              ),
                              child: Container(
                                width: 38,
                                height: 38,
                                decoration: BoxDecoration(
                                  color: primarySoft,
                                  borderRadius: BorderRadius.circular(11),
                                  border: Border.all(color: border),
                                ),
                                child: Icon(
                                  Icons.edit_note_rounded,
                                  size: 20,
                                  color: primary,
                                ),
                              ),
                            ),
                          ],
                          const SizedBox(width: 8),
                          InkWell(
                            borderRadius: BorderRadius.circular(11),
                            onTap: () => themeProvider.toggleTheme(),
                            child: Container(
                              width: 38,
                              height: 38,
                              decoration: BoxDecoration(
                                color: surface,
                                borderRadius: BorderRadius.circular(11),
                                border: Border.all(color: border),
                              ),
                              child: Icon(
                                isDark
                                    ? Icons.light_mode_outlined
                                    : Icons.dark_mode_outlined,
                                size: 19,
                                color: textSecondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // 2. Crisp Search Input
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(18, 16, 18, 0),
                      child: TextField(
                        controller: _searchController,
                        onChanged: (v) => setState(() => _searchQuery = v),
                        style: GoogleFonts.notoSansEthiopic(
                          fontSize: 13.5,
                          color: textPrimary,
                        ),
                        decoration: InputDecoration(
                          hintText: 'ትምህርት፣ ርዕስ ወይም መምህር ይፈልጉ...',
                          hintStyle: GoogleFonts.notoSansEthiopic(
                            fontSize: 13,
                            color: textSecondary,
                          ),
                          prefixIcon: Icon(
                            Icons.search_rounded,
                            size: 20,
                            color: textSecondary,
                          ),
                          suffixIcon: _searchQuery.isNotEmpty
                              ? IconButton(
                                  onPressed: () {
                                    _searchController.clear();
                                    setState(() => _searchQuery = '');
                                  },
                                  icon: Icon(
                                    Icons.close_rounded,
                                    size: 18,
                                    color: textSecondary,
                                  ),
                                )
                              : null,
                          filled: true,
                          fillColor: surface,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(color: border),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(color: border),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(color: primary, width: 1.4),
                          ),
                        ),
                      ),
                    ),
                  ),

                  // 3. Segmented Tab Filter Bar
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            _LearningFilterChip(
                              label: 'ሁሉም',
                              icon: Icons.grid_view_rounded,
                              selected: _filter == _LearningFilter.all,
                              primary: primary,
                              onPrimary: onPrimary,
                              surface: surface,
                              border: border,
                              textColor: textSecondary,
                              onTap: () => setState(
                                () => _filter = _LearningFilter.all,
                              ),
                            ),
                            const SizedBox(width: 7),
                            _LearningFilterChip(
                              label: 'ጽሑፎች',
                              icon: Icons.article_outlined,
                              selected: _filter == _LearningFilter.article,
                              primary: primary,
                              onPrimary: onPrimary,
                              surface: surface,
                              border: border,
                              textColor: textSecondary,
                              onTap: () => setState(
                                () => _filter = _LearningFilter.article,
                              ),
                            ),
                            const SizedBox(width: 7),
                            _LearningFilterChip(
                              label: 'ቪዲዮዎች',
                              icon: Icons.play_circle_outline_rounded,
                              selected: _filter == _LearningFilter.video,
                              primary: primary,
                              onPrimary: onPrimary,
                              surface: surface,
                              border: border,
                              textColor: textSecondary,
                              onTap: () => setState(
                                () => _filter = _LearningFilter.video,
                              ),
                            ),
                            const SizedBox(width: 7),
                            _LearningFilterChip(
                              label: 'የተቀመጡ',
                              icon: Icons.bookmark_border_rounded,
                              selected: _filter == _LearningFilter.bookmarked,
                              primary: primary,
                              onPrimary: onPrimary,
                              surface: surface,
                              border: border,
                              textColor: textSecondary,
                              onTap: () => setState(
                                () => _filter = _LearningFilter.bookmarked,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  // 4. Body States
                  if (_isLoading)
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 56),
                        child: Center(
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: primary,
                          ),
                        ),
                      ),
                    )
                  else if (_error != null)
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(18, 12, 18, 32),
                        child: Container(
                          padding: const EdgeInsets.all(22),
                          decoration: BoxDecoration(
                            color: surface,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: border),
                          ),
                          child: Column(
                            children: [
                              Icon(
                                Icons.cloud_off_rounded,
                                size: 32,
                                color: textSecondary,
                              ),
                              const SizedBox(height: 10),
                              Text(
                                _error!,
                                textAlign: TextAlign.center,
                                style: GoogleFonts.notoSansEthiopic(
                                  fontSize: 13,
                                  color: textSecondary,
                                ),
                              ),
                              const SizedBox(height: 12),
                              TextButton(
                                onPressed: _fetchLearningContent,
                                child: Text(
                                  'እንደገና ሞክር',
                                  style: GoogleFonts.notoSansEthiopic(
                                    color: primary,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    )
                  else if (items.isEmpty)
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(18, 12, 18, 32),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 32,
                          ),
                          decoration: BoxDecoration(
                            color: surface,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: border),
                          ),
                          child: Column(
                            children: [
                              Container(
                                width: 46,
                                height: 46,
                                decoration: BoxDecoration(
                                  color: primarySoft,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Icon(
                                  Icons.menu_book_rounded,
                                  color: primary,
                                  size: 22,
                                ),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                'ምንም ትምህርት አልተገኘም',
                                style: GoogleFonts.notoSansEthiopic(
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w700,
                                  color: textPrimary,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'አዲስ መንፈሳዊ ትምህርት ወይም ጽሑፍ ሲታከል እዚህ ይታያል።',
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
                    )
                  else ...[
                    // Featured Study Spotlight Card
                    if (featured != null)
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(18, 0, 18, 18),
                          child: _FeaturedStudyCard(
                            content: featured,
                            isDark: isDark,
                            onTap: () => _openContent(featured),
                          ),
                        ),
                      ),

                    // Section Header for Library List
                    if (listItems.isNotEmpty)
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(18, 0, 18, 10),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'ሁሉም ትምህርቶች',
                                style: GoogleFonts.notoSerifEthiopic(
                                  fontSize: 15.5,
                                  fontWeight: FontWeight.w700,
                                  color: textPrimary,
                                ),
                              ),
                              Text(
                                '${listItems.length} ዝርዝር',
                                style: GoogleFonts.notoSansEthiopic(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w600,
                                  color: textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                    // Compact Editorial Library Rows
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(18, 0, 18, 28),
                      sliver: SliverList.separated(
                        itemCount: listItems.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (_, index) {
                          final item = listItems[index];
                          return _CompactStudyRow(
                            content: item,
                            onTap: () => _openContent(item),
                            onComment: () => _showComments(item),
                            onChanged: () => setState(() {}),
                          );
                        },
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ── FEATURED STUDY SPOTLIGHT CARD ───────────────────────────────────────────

class _FeaturedStudyCard extends StatelessWidget {
  final LearningContent content;
  final bool isDark;
  final VoidCallback onTap;

  const _FeaturedStudyCard({
    required this.content,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final topColor = isDark ? AppColors.darkSurface2 : AppColors.primaryColor;
    final bottomColor =
        isDark ? AppColors.darkSurface : AppColors.primaryDeep;
    final gold = isDark ? AppColors.accentDark : AppColors.accentColor;
    final isVideo = content.type == 'video';

    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [topColor, bottomColor],
          ),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isDark
                ? AppColors.darkBorder
                : Colors.white.withValues(alpha: 0.12),
          ),
        ),
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: gold.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(99),
                    border: Border.all(color: gold.withValues(alpha: 0.45)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        isVideo
                            ? Icons.play_circle_filled_rounded
                            : Icons.auto_stories_rounded,
                        size: 13,
                        color: Colors.white,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        'ተመራጭ ትምህርት',
                        style: GoogleFonts.notoSansEthiopic(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                if (content.duration.isNotEmpty && content.duration != 'N/A')
                  Text(
                    content.duration,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: Colors.white.withValues(alpha: 0.78),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              content.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.notoSerifEthiopic(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: Colors.white,
                height: 1.28,
              ),
            ),
            if (content.description.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                content.description,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.notoSansEthiopic(
                  fontSize: 12.5,
                  color: Colors.white.withValues(alpha: 0.78),
                  height: 1.45,
                ),
              ),
            ],
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: Text(
                    content.author.isNotEmpty ? content.author : 'የትምህርት ክፍል',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.notoSansEthiopic(
                      fontSize: 11.5,
                      color: Colors.white.withValues(alpha: 0.75),
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(99),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        isVideo ? 'ይመልከቱ' : 'ያንብቡ',
                        style: GoogleFonts.notoSansEthiopic(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF10171F),
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Icon(
                        Icons.arrow_forward_rounded,
                        size: 14,
                        color: Color(0xFF10171F),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ── COMPACT EDITORIAL LIBRARY ROW ───────────────────────────────────────────

class _CompactStudyRow extends StatefulWidget {
  final LearningContent content;
  final VoidCallback onTap;
  final VoidCallback onComment;
  final VoidCallback onChanged;

  const _CompactStudyRow({
    required this.content,
    required this.onTap,
    required this.onComment,
    required this.onChanged,
  });

  @override
  State<_CompactStudyRow> createState() => _CompactStudyRowState();
}

class _CompactStudyRowState extends State<_CompactStudyRow> {
  Future<void> _toggleLike() async {
    final prev = widget.content.isLiked;
    final prevLikes = widget.content.likes;
    setState(() {
      widget.content.isLiked = !prev;
      widget.content.likes += widget.content.isLiked ? 1 : -1;
    });
    final res = await LearningService.toggleLike(widget.content.id);
    if (res['success'] != true && mounted) {
      setState(() {
        widget.content.isLiked = prev;
        widget.content.likes = prevLikes;
      });
    } else {
      widget.onChanged();
    }
  }

  Future<void> _toggleBookmark() async {
    final prev = widget.content.isBookmarked;
    setState(() => widget.content.isBookmarked = !prev);
    final res = await LearningService.toggleBookmark(widget.content.id);
    if (res['success'] != true && mounted) {
      setState(() => widget.content.isBookmarked = prev);
    } else {
      widget.onChanged();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.watch<ThemeProvider>().isDarkMode(context);
    final surface = isDark ? AppColors.darkSurface : AppColors.surfaceColor;
    final border = isDark ? AppColors.darkBorder : AppColors.borderColor;
    final primary = isDark ? AppColors.darkPrimary : AppColors.primaryColor;
    final primarySoft =
        isDark ? AppColors.darkPrimarySoft : AppColors.primarySoft;
    final infoColor = isDark ? AppColors.infoDark : AppColors.infoLight;
    final gold = isDark ? AppColors.accentDark : AppColors.accentColor;
    final danger = isDark ? AppColors.dangerDark : AppColors.dangerLight;
    final textPrimary =
        isDark ? AppColors.textDarkPrimary : AppColors.textPrimary;
    final textSecondary =
        isDark ? AppColors.textDarkSecondary : AppColors.textSecondary;

    final isVideo = widget.content.type == 'video';
    final hasImage = widget.content.imageUrl.isNotEmpty;

    String dateLabel;
    try {
      dateLabel =
          EthiopianDate.fromGregorian(widget.content.publishDate).toString();
    } catch (_) {
      final d = widget.content.publishDate;
      dateLabel =
          '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
    }

    return InkWell(
      borderRadius: BorderRadius.circular(15),
      onTap: widget.onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: surface,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: border),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Compact Square Cover or Icon Tile
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: SizedBox(
                width: 78,
                height: 78,
                child: hasImage
                    ? Stack(
                        fit: StackFit.expand,
                        children: [
                          CachedNetworkImage(
                            imageUrl: widget.content.imageUrl,
                            fit: BoxFit.cover,
                            errorWidget: (_, __, ___) => _StudyPlaceholder(
                              isVideo: isVideo,
                              bg: isVideo
                                  ? infoColor.withValues(alpha: 0.14)
                                  : primarySoft,
                              fg: isVideo ? infoColor : primary,
                            ),
                          ),
                          if (isVideo)
                            Center(
                              child: Container(
                                width: 30,
                                height: 30,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Colors.black.withValues(alpha: 0.62),
                                ),
                                child: const Icon(
                                  Icons.play_arrow_rounded,
                                  color: Colors.white,
                                  size: 18,
                                ),
                              ),
                            ),
                        ],
                      )
                    : _StudyPlaceholder(
                        isVideo: isVideo,
                        bg: isVideo
                            ? infoColor.withValues(alpha: isDark ? 0.18 : 0.12)
                            : primarySoft,
                        fg: isVideo ? infoColor : primary,
                      ),
              ),
            ),
            const SizedBox(width: 12),

            // Metadata & Actions
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 2.5,
                          ),
                          decoration: BoxDecoration(
                            color: isVideo
                                ? infoColor.withValues(
                                    alpha: isDark ? 0.16 : 0.1,
                                  )
                                : primarySoft,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            widget.content.category.isNotEmpty
                                ? widget.content.category
                                : (isVideo ? 'ቪዲዮ' : 'ጽሑፍ'),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.notoSansEthiopic(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w700,
                              color: isVideo ? infoColor : primary,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        dateLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.notoSansEthiopic(
                          fontSize: 10,
                          color: textSecondary,
                        ),
                      ),
                      const SizedBox(width: 4),
                      InkWell(
                        borderRadius: BorderRadius.circular(6),
                        onTap: _toggleBookmark,
                        child: Padding(
                          padding: const EdgeInsets.all(2),
                          child: Icon(
                            widget.content.isBookmarked
                                ? Icons.bookmark_rounded
                                : Icons.bookmark_border_rounded,
                            size: 18,
                            color: widget.content.isBookmarked
                                ? gold
                                : textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  Text(
                    widget.content.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.notoSansEthiopic(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: textPrimary,
                      height: 1.32,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          widget.content.author.isNotEmpty
                              ? widget.content.author
                              : 'የትምህርት ክፍል',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.notoSansEthiopic(
                            fontSize: 11,
                            color: textSecondary,
                          ),
                        ),
                      ),
                      InkWell(
                        borderRadius: BorderRadius.circular(6),
                        onTap: _toggleLike,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 5,
                            vertical: 2,
                          ),
                          child: Row(
                            children: [
                              Icon(
                                widget.content.isLiked
                                    ? Icons.favorite_rounded
                                    : Icons.favorite_border_rounded,
                                size: 16,
                                color: widget.content.isLiked
                                    ? danger
                                    : textSecondary,
                              ),
                              if (widget.content.likes > 0) ...[
                                const SizedBox(width: 3),
                                Text(
                                  '${widget.content.likes}',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: textSecondary,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 4),
                      InkWell(
                        borderRadius: BorderRadius.circular(6),
                        onTap: widget.onComment,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 5,
                            vertical: 2,
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.chat_bubble_outline_rounded,
                                size: 15,
                                color: textSecondary,
                              ),
                              if (widget.content.commentCount > 0) ...[
                                const SizedBox(width: 3),
                                Text(
                                  '${widget.content.commentCount}',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: textSecondary,
                                  ),
                                ),
                              ],
                            ],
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
    );
  }
}

class _StudyPlaceholder extends StatelessWidget {
  final bool isVideo;
  final Color bg;
  final Color fg;

  const _StudyPlaceholder({
    required this.isVideo,
    required this.bg,
    required this.fg,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: bg,
      alignment: Alignment.center,
      child: Icon(
        isVideo ? Icons.play_circle_filled_rounded : Icons.menu_book_rounded,
        size: 28,
        color: fg,
      ),
    );
  }
}

// ── FILTER CHIP ─────────────────────────────────────────────────────────────

class _LearningFilterChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final Color primary;
  final Color onPrimary;
  final Color surface;
  final Color border;
  final Color textColor;
  final VoidCallback onTap;

  const _LearningFilterChip({
    required this.label,
    required this.icon,
    required this.selected,
    required this.primary,
    required this.onPrimary,
    required this.surface,
    required this.border,
    required this.textColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(99),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? primary : surface,
          borderRadius: BorderRadius.circular(99),
          border: Border.all(color: selected ? primary : border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 15, color: selected ? onPrimary : textColor),
            const SizedBox(width: 5),
            Text(
              label,
              style: GoogleFonts.notoSansEthiopic(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: selected ? onPrimary : textColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── LEARNING COMMENTS SHEET ─────────────────────────────────────────────────

class _LearningCommentsSheet extends StatefulWidget {
  final LearningContent content;
  final ValueChanged<int> onCountChanged;

  const _LearningCommentsSheet({
    required this.content,
    required this.onCountChanged,
  });

  @override
  State<_LearningCommentsSheet> createState() => _LearningCommentsSheetState();
}

class _LearningCommentsSheetState extends State<_LearningCommentsSheet> {
  final _controller = TextEditingController();
  List<Comment> _comments = [];
  bool _isLoading = true;
  bool _isPosting = false;

  @override
  void initState() {
    super.initState();
    _fetch();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _fetch() async {
    setState(() => _isLoading = true);
    final res = await LearningService.getComments(widget.content.id);
    if (!mounted) return;
    if (res['success'] == true && res['data'] is List) {
      setState(() {
        _comments = (res['data'] as List)
            .map((c) => Comment.fromJson(c as Map<String, dynamic>))
            .toList();
        _isLoading = false;
      });
    } else {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _submit() async {
    final text = _controller.text.trim();
    if (text.isEmpty || _isPosting) return;
    setState(() => _isPosting = true);
    final res = await LearningService.addComment(widget.content.id, text);
    if (!mounted) return;
    if (res['success'] == true && res['data'] is Map<String, dynamic>) {
      setState(() {
        _comments.insert(
          0,
          Comment.fromJson(res['data'] as Map<String, dynamic>),
        );
        _controller.clear();
        _isPosting = false;
      });
      widget.onCountChanged(_comments.length);
    } else {
      setState(() => _isPosting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.watch<ThemeProvider>().isDarkMode(context);
    final surface = isDark ? AppColors.darkSurface : AppColors.surfaceColor;
    final border = isDark ? AppColors.darkBorder : AppColors.borderColor;
    final primary = isDark ? AppColors.darkPrimary : AppColors.primaryColor;
    final onPrimary =
        isDark ? AppColors.darkOnPrimary : AppColors.onPrimary;
    final textPrimary =
        isDark ? AppColors.textDarkPrimary : AppColors.textPrimary;
    final textSecondary =
        isDark ? AppColors.textDarkSecondary : AppColors.textSecondary;

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Container(
        height: MediaQuery.of(context).size.height * 0.65,
        decoration: BoxDecoration(
          color: surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          border: Border(top: BorderSide(color: border)),
        ),
        child: Column(
          children: [
            const SizedBox(height: 10),
            Container(
              width: 38,
              height: 4,
              decoration: BoxDecoration(
                color: border,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'አስተያየቶች (${_comments.length})',
                    style: GoogleFonts.notoSerifEthiopic(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: textPrimary,
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: Icon(
                      Icons.close_rounded,
                      color: textSecondary,
                      size: 20,
                    ),
                  ),
                ],
              ),
            ),
            Divider(height: 1, color: border),
            Expanded(
              child: _isLoading
                  ? Center(child: CircularProgressIndicator(color: primary))
                  : _comments.isEmpty
                      ? Center(
                          child: Text(
                            'እስካሁን አስተያየት የለም',
                            style: GoogleFonts.notoSansEthiopic(
                              color: textSecondary,
                              fontSize: 13,
                            ),
                          ),
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.all(16),
                          itemCount: _comments.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 12),
                          itemBuilder: (_, i) {
                            final c = _comments[i];
                            return Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                CircleAvatar(
                                  radius: 16,
                                  backgroundColor: isDark
                                      ? AppColors.darkPrimarySoft
                                      : AppColors.primarySoft,
                                  child: Text(
                                    c.author.isNotEmpty
                                        ? c.author.characters.first
                                        : 'አ',
                                    style: TextStyle(
                                      color: primary,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        c.author,
                                        style: GoogleFonts.notoSansEthiopic(
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w700,
                                          color: textPrimary,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        c.text,
                                        style: GoogleFonts.notoSansEthiopic(
                                          fontSize: 12.5,
                                          color: textSecondary,
                                          height: 1.45,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 14),
              decoration: BoxDecoration(
                border: Border(top: BorderSide(color: border)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      style: GoogleFonts.notoSansEthiopic(
                        color: textPrimary,
                        fontSize: 13.5,
                      ),
                      decoration: InputDecoration(
                        hintText: 'አስተያየትዎን ይጻፉ...',
                        hintStyle: GoogleFonts.notoSansEthiopic(
                          color: textSecondary,
                          fontSize: 13,
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    onPressed: _isPosting ? null : _submit,
                    style: IconButton.styleFrom(
                      backgroundColor: primary,
                      foregroundColor: onPrimary,
                      fixedSize: const Size(42, 42),
                    ),
                    icon: _isPosting
                        ? SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: onPrimary,
                            ),
                          )
                        : const Icon(Icons.send_rounded, size: 18),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
