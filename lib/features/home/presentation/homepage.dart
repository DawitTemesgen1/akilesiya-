import 'package:amde_haymanot_abalat_guday/core/constants/app_colors.dart';
import 'package:amde_haymanot_abalat_guday/core/network/api_service.dart';
import 'package:amde_haymanot_abalat_guday/core/providers/tenant_provider.dart';
import 'package:amde_haymanot_abalat_guday/core/providers/theme_provider.dart';
import 'package:amde_haymanot_abalat_guday/core/providers/user_provider.dart';
import 'package:amde_haymanot_abalat_guday/features/admin/presentation/post_general_home.dart';
import 'package:amde_haymanot_abalat_guday/features/admin/presentation/post_management.dart';
import 'package:amde_haymanot_abalat_guday/features/home/data/private_feed_service.dart';
import 'package:amde_haymanot_abalat_guday/features/home/data/public_feed_service.dart';
import 'package:amde_haymanot_abalat_guday/features/home/presentation/home_screen.dart';
import 'package:amde_haymanot_abalat_guday/features/home/presentation/post_detail_page.dart';
import 'package:amde_haymanot_abalat_guday/features/home/presentation/private_homepage.dart';
import 'package:amde_haymanot_abalat_guday/l10n/app_localizations.dart';
import 'package:amde_haymanot_abalat_guday/shared/models/comment.dart';
import 'package:amde_haymanot_abalat_guday/shared/models/etcalendar.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax/iconsax.dart';
import 'package:provider/provider.dart';

// ── MODELS & ENUMS (Shared with PostDetailPage & Post Management) ───────────

enum PostType { event, announcement, news, prayer }

class UnifiedPost {
  final String id;
  final String title;
  final String description;
  final String? imageUrl;
  final String author;
  final String? authorAvatar;
  final DateTime date;
  final PostType type;
  int likes;
  bool isLiked;
  int commentCount;
  final String location;
  final DateTime? eventDate;
  final bool isImportant;

  final bool isPrivate;
  final String? tenantId;
  final String? tenantName;
  final List<String> targetGroups;

  UnifiedPost({
    required this.id,
    required this.title,
    required this.description,
    this.imageUrl,
    required this.author,
    this.authorAvatar,
    required this.date,
    required this.type,
    this.likes = 0,
    this.isLiked = false,
    this.commentCount = 0,
    this.location = '',
    this.eventDate,
    this.isImportant = false,
    this.isPrivate = false,
    this.tenantId,
    this.tenantName,
    this.targetGroups = const [],
  });

  static PostType _parsePostType(String? typeStr) {
    switch (typeStr?.toLowerCase().trim()) {
      case 'event':
        return PostType.event;
      case 'announcement':
        return PostType.announcement;
      case 'news':
        return PostType.news;
      case 'prayer':
        return PostType.prayer;
      default:
        return PostType.news;
    }
  }

  static String? _buildFullUrl(String? pathOrUrl) {
    if (pathOrUrl == null || pathOrUrl.isEmpty) return null;
    return ApiService.getImageUrl(pathOrUrl);
  }

  static DateTime _parseDateTime(dynamic dateValue, {DateTime? fallback}) {
    if (dateValue == null) return fallback ?? DateTime.now();
    try {
      if (dateValue is DateTime) return dateValue;
      if (dateValue is String && dateValue.isNotEmpty) {
        final parsed = DateTime.tryParse(dateValue);
        if (parsed != null) return parsed;
      }
    } catch (_) {}
    return fallback ?? DateTime.now();
  }

  static int _safeParseInt(dynamic value, {int fallback = 0}) {
    if (value == null) return fallback;
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value) ?? fallback;
    return fallback;
  }

  static bool _parseBool(dynamic value) {
    if (value == null) return false;
    if (value is bool) return value;
    return value == 1 || value == '1' || value == 'true';
  }

  static List<String> _parseTargetGroups(dynamic value) {
    if (value == null) return [];
    if (value is List) return value.whereType<String>().toList();
    if (value is String && value.isNotEmpty) {
      return value
          .split(',')
          .map((s) => s.trim())
          .where((s) => s.isNotEmpty)
          .toList();
    }
    return [];
  }

  factory UnifiedPost.fromPublicPost(Map<String, dynamic> json) {
    return UnifiedPost(
      id: json['id']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      imageUrl: _buildFullUrl(json['imageUrl']?.toString()),
      author: json['author']?.toString() ?? '',
      authorAvatar: _buildFullUrl(json['authorAvatar']?.toString()),
      date: _parseDateTime(json['date']),
      type: _parsePostType(json['type']?.toString()),
      likes: _safeParseInt(json['likes']),
      isLiked: _parseBool(json['isLiked']),
      commentCount: _safeParseInt(json['commentCount']),
      location: json['location']?.toString() ?? '',
      eventDate: json['eventDate'] != null
          ? _parseDateTime(json['eventDate'])
          : null,
      isImportant: _parseBool(json['isImportant']),
      isPrivate: false,
      targetGroups: _parseTargetGroups(json['targetGroups']),
    );
  }

  factory UnifiedPost.fromPrivatePost(
    Map<String, dynamic> json, {
    String? tenantName,
  }) {
    return UnifiedPost(
      id: json['id']?.toString() ?? UniqueKey().toString(),
      title: json['title']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      imageUrl: _buildFullUrl(json['imageUrl']?.toString()),
      author: json['author']?.toString() ?? '',
      authorAvatar: _buildFullUrl(json['authorAvatar']?.toString()),
      date: _parseDateTime(json['date']),
      type: _parsePostType(json['type']?.toString()),
      likes: _safeParseInt(json['likes']),
      isLiked: _parseBool(json['isLiked']),
      commentCount: _safeParseInt(json['commentCount']),
      location: json['location']?.toString() ?? '',
      eventDate: json['eventDate'] != null
          ? _parseDateTime(json['eventDate'])
          : null,
      isImportant: _parseBool(json['isImportant']),
      isPrivate: true,
      tenantId: json['tenantId']?.toString(),
      tenantName: tenantName,
      targetGroups: _parseTargetGroups(json['targetGroups']),
    );
  }
}

// ── UNIFIED HOME PAGE (Brand Palette Studio Layout) ─────────────────────────

class UnifiedHomePage extends StatefulWidget {
  final ValueChanged<int>? onNavigateTab;

  const UnifiedHomePage({super.key, this.onNavigateTab});

  @override
  State<UnifiedHomePage> createState() => _UnifiedHomePageState();
}

class _UnifiedHomePageState extends State<UnifiedHomePage> {
  List<UnifiedPost> _posts = [];
  bool _isLoading = true;
  String? _error;
  SundaySchool? _userSundaySchool;
  PostType? _selectedFilter;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadUnifiedFeed());
  }

  Future<void> _loadUnifiedFeed() async {
    if (!mounted) return;
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final userProvider = context.read<UserProvider>();
      final tenantId = userProvider.userProfile?['tenant_id']?.toString();
      final List<UnifiedPost> allPosts = [];

      // 1. Public posts
      try {
        final publicRes = await PublicFeedService.getPublicPosts();
        if (publicRes['success'] == true && publicRes['data'] is List) {
          for (final item in publicRes['data'] as List) {
            if (item is Map<String, dynamic>) {
              try {
                allPosts.add(UnifiedPost.fromPublicPost(item));
              } catch (_) {}
            }
          }
        }
      } catch (e) {
        debugPrint('Public posts load error: $e');
      }

      // 2. Private Sunday School posts
      if (tenantId != null && tenantId.isNotEmpty) {
        try {
          final privateRes = await PrivateFeedService.getPrivatePosts(tenantId);
          if (privateRes['success'] == true) {
            final data = privateRes['data'];
            if (data is Map && data['tenant'] is Map<String, dynamic>) {
              try {
                _userSundaySchool = SundaySchool.fromJson(
                  data['tenant'] as Map<String, dynamic>,
                );
              } catch (_) {}
            }
            List? privateList;
            if (data is Map && data['posts'] is List) {
              privateList = data['posts'] as List;
            } else if (data is List) {
              privateList = data;
            }
            if (privateList != null) {
              for (final item in privateList) {
                if (item is Map<String, dynamic>) {
                  try {
                    allPosts.add(
                      UnifiedPost.fromPrivatePost(
                        item,
                        tenantName: _userSundaySchool?.name,
                      ),
                    );
                  } catch (_) {}
                }
              }
            }
          }
        } catch (e) {
          debugPrint('Private posts load error: $e');
        }
      }

      allPosts.sort((a, b) => b.date.compareTo(a.date));

      if (mounted) {
        setState(() {
          _posts = allPosts;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = 'መረጃዎችን መጫን አልተቻለም። እባክዎ እንደገና ይሞክሩ።';
          _isLoading = false;
        });
      }
    }
  }

  void _showComments(UnifiedPost post) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _CommentsSheet(
        post: post,
        onCommentCountChanged: (count) =>
            setState(() => post.commentCount = count),
      ),
    );
  }

  void _openAdminPostSheet(bool canManagePublic, bool isSuperior) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface = isDark ? AppColors.darkSurface : AppColors.surfaceColor;
    final textPrimary =
        isDark ? AppColors.textDarkPrimary : AppColors.textPrimary;
    final primary = isDark ? AppColors.darkPrimary : AppColors.primaryColor;

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 38,
                  height: 4,
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.darkBorder : AppColors.borderColor,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'መረጃ እና ማስታወቂያ አስተዳደር',
                style: GoogleFonts.notoSerifEthiopic(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: textPrimary,
                ),
              ),
              const SizedBox(height: 12),
              if (canManagePublic || isSuperior)
                ListTile(
                  leading: Icon(Iconsax.global, color: primary),
                  title: Text(
                    'አጠቃላይ ማስታወቂያዎች',
                    style: GoogleFonts.notoSansEthiopic(
                      color: textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  onTap: () {
                    Navigator.pop(ctx);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const AdminPublicPostManagementScreen(),
                      ),
                    ).then((_) => _loadUnifiedFeed());
                  },
                ),
              ListTile(
                leading: Icon(Iconsax.building_4, color: primary),
                title: Text(
                  'የሰንበት ት/ቤት ውስጣዊ ማስታወቂያዎች',
                  style: GoogleFonts.notoSansEthiopic(
                    color: textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                onTap: () {
                  Navigator.pop(ctx);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const AdminPostManagementScreen(),
                    ),
                  ).then((_) => _loadUnifiedFeed());
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _firstName(String fullName) {
    final trimmed = fullName.trim();
    if (trimmed.isEmpty) return 'አባል';
    return trimmed.split(RegExp(r'\s+')).first;
  }

  String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return 'አ';
    if (parts.length == 1) return parts.first.characters.take(1).toString();
    return '${parts[0].characters.take(1)}${parts[1].characters.take(1)}';
  }

  @override
  Widget build(BuildContext context) {
    final userProvider = context.watch<UserProvider>();
    final tenantProvider = context.watch<TenantProvider>();
    final themeProvider = context.watch<ThemeProvider>();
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
    final gold = isDark ? AppColors.accentDark : AppColors.accentColor;

    final profile = userProvider.userProfile ?? const <String, dynamic>{};
    final fullName = (profile['full_name'] ??
            profile['christian_name'] ??
            'የሰንበት ት/ቤት አባል')
        .toString();
    final memberId = (profile['member_id'] ?? '—').toString();
    final schoolName = tenantProvider.currentTenant?.name ??
        _userSundaySchool?.name ??
        'ዓምደ ሃይማኖት ሰንበት ት/ቤት';
    final department = (profile['desired_service_department'] ??
            profile['service_department'] ??
            profile['spiritual_class'] ??
            'የሰንበት ትምህርት ቤት አባል')
        .toString();
    final spiritualLevel = (profile['spiritual_class'] ??
            profile['spiritual_education_level'] ??
            'መደበኛ')
        .toString();
    final startYear =
        (profile['sunday_school_start_year'] ?? '—').toString();
    final isActiveMember = profile['service_status'] != 'inactive';

    final filteredPosts = _selectedFilter == null
        ? _posts
        : _posts.where((p) => p.type == _selectedFilter).toList();

    final canManagePosts = userProvider.canManagePublicPosts ||
        userProvider.roles.contains('superior_admin') ||
        userProvider.roles.contains('admin');

    return Scaffold(
      backgroundColor: bgColor,
      floatingActionButton: canManagePosts
          ? FloatingActionButton(
              onPressed: () => _openAdminPostSheet(
                userProvider.canManagePublicPosts,
                userProvider.roles.contains('superior_admin'),
              ),
              backgroundColor: primary,
              foregroundColor: onPrimary,
              elevation: 2,
              child: const Icon(Iconsax.edit_2, size: 22),
            )
          : null,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _loadUnifiedFeed,
          color: primary,
          backgroundColor: surface,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 680),
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  // 1. Editorial Greeting Header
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
                                  'ሰላም፣ ${_firstName(fullName)}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.notoSerifEthiopic(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w700,
                                    color: textPrimary,
                                    height: 1.2,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  schoolName,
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
                                size: 18,
                                color: textSecondary,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          InkWell(
                            borderRadius: BorderRadius.circular(20),
                            onTap: () => widget.onNavigateTab?.call(3),
                            child: Stack(
                              clipBehavior: Clip.none,
                              children: [
                                Container(
                                  width: 40,
                                  height: 40,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: primary,
                                  ),
                                  alignment: Alignment.center,
                                  child: Text(
                                    _initials(fullName),
                                    style: GoogleFonts.notoSansEthiopic(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color: onPrimary,
                                    ),
                                  ),
                                ),
                                Positioned(
                                  top: -1,
                                  right: -1,
                                  child: Container(
                                    width: 10,
                                    height: 10,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: gold,
                                      border: Border.all(
                                        color: bgColor,
                                        width: 2,
                                      ),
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

                  // 2. Signature Member ID Hero Card
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(18, 16, 18, 0),
                      child: _MemberIdHeroCard(
                        isDark: isDark,
                        fullName: fullName,
                        memberId: memberId,
                        department: department,
                        spiritualLevel: spiritualLevel,
                        startYear: startYear,
                        isActive: isActiveMember,
                      ),
                    ),
                  ),

                  // 3. 4-Column Quick Action Grid
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(18, 16, 18, 0),
                      child: Row(
                        children: [
                          Expanded(
                            child: _QuickActionTile(
                              icon: Iconsax.book_1,
                              label: 'ትምህርት',
                              surface: surface,
                              border: border,
                              iconBg: primarySoft,
                              iconColor: primary,
                              labelColor: textPrimary,
                              onTap: () => widget.onNavigateTab?.call(2),
                            ),
                          ),
                          const SizedBox(width: 9),
                          Expanded(
                            child: _QuickActionTile(
                              icon: Iconsax.messages_1,
                              label: 'መልዕክት',
                              surface: surface,
                              border: border,
                              iconBg: primarySoft,
                              iconColor: primary,
                              labelColor: textPrimary,
                              onTap: () => widget.onNavigateTab?.call(1),
                            ),
                          ),
                          const SizedBox(width: 9),
                          Expanded(
                            child: _QuickActionTile(
                              icon: Iconsax.personalcard,
                              label: 'መገለጫ',
                              surface: surface,
                              border: border,
                              iconBg: primarySoft,
                              iconColor: primary,
                              labelColor: textPrimary,
                              onTap: () => widget.onNavigateTab?.call(3),
                            ),
                          ),
                          const SizedBox(width: 9),
                          Expanded(
                            child: _QuickActionTile(
                              icon: Icons.apps_rounded,
                              label: 'አገልግሎት',
                              surface: surface,
                              border: border,
                              iconBg: primarySoft,
                              iconColor: primary,
                              labelColor: textPrimary,
                              onTap: () => HomeScreen.openDrawer(context),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // 4. Section Header + Filter Chips
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(18, 22, 18, 10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'የሳምንቱ መረጃዎች',
                                style: GoogleFonts.notoSerifEthiopic(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: textPrimary,
                                ),
                              ),
                              Text(
                                '${filteredPosts.length} መረጃዎች',
                                style: GoogleFonts.notoSansEthiopic(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w600,
                                  color: primary,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              children: [
                                _FilterPill(
                                  label: 'ሁሉም',
                                  selected: _selectedFilter == null,
                                  primary: primary,
                                  onPrimary: onPrimary,
                                  surface: surface,
                                  border: border,
                                  textColor: textSecondary,
                                  onTap: () =>
                                      setState(() => _selectedFilter = null),
                                ),
                                const SizedBox(width: 7),
                                _FilterPill(
                                  label: 'መርሐ ግብር',
                                  selected: _selectedFilter == PostType.event,
                                  primary: primary,
                                  onPrimary: onPrimary,
                                  surface: surface,
                                  border: border,
                                  textColor: textSecondary,
                                  onTap: () => setState(
                                    () => _selectedFilter = PostType.event,
                                  ),
                                ),
                                const SizedBox(width: 7),
                                _FilterPill(
                                  label: 'ማስታወቂያ',
                                  selected:
                                      _selectedFilter == PostType.announcement,
                                  primary: primary,
                                  onPrimary: onPrimary,
                                  surface: surface,
                                  border: border,
                                  textColor: textSecondary,
                                  onTap: () => setState(
                                    () =>
                                        _selectedFilter = PostType.announcement,
                                  ),
                                ),
                                const SizedBox(width: 7),
                                _FilterPill(
                                  label: 'ዜና',
                                  selected: _selectedFilter == PostType.news,
                                  primary: primary,
                                  onPrimary: onPrimary,
                                  surface: surface,
                                  border: border,
                                  textColor: textSecondary,
                                  onTap: () => setState(
                                    () => _selectedFilter = PostType.news,
                                  ),
                                ),
                                const SizedBox(width: 7),
                                _FilterPill(
                                  label: 'ጸሎት',
                                  selected: _selectedFilter == PostType.prayer,
                                  primary: primary,
                                  onPrimary: onPrimary,
                                  surface: surface,
                                  border: border,
                                  textColor: textSecondary,
                                  onTap: () => setState(
                                    () => _selectedFilter = PostType.prayer,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // 5. Feed Body (Loading / Error / Empty / Editorial Cards)
                  if (_isLoading)
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 48),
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
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: surface,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: border),
                          ),
                          child: Column(
                            children: [
                              Icon(
                                Icons.cloud_off_outlined,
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
                                onPressed: _loadUnifiedFeed,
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
                  else if (filteredPosts.isEmpty)
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(18, 8, 18, 32),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 28,
                          ),
                          decoration: BoxDecoration(
                            color: surface,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: border),
                          ),
                          child: Column(
                            children: [
                              Container(
                                width: 44,
                                height: 44,
                                decoration: BoxDecoration(
                                  color: primarySoft,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Icon(
                                  Iconsax.document_text,
                                  color: primary,
                                  size: 22,
                                ),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                'ምንም መረጃ አልተገኘም',
                                style: GoogleFonts.notoSansEthiopic(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: textPrimary,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'አዲስ መርሐ ግብር ወይም ማስታወቂያ ሲለጠፍ እዚህ ይታያል።',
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
                  else
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(18, 2, 18, 28),
                      sliver: SliverList.separated(
                        itemCount: filteredPosts.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final post = filteredPosts[index];
                          return PostCard(
                            post: post,
                            onInteraction: () => setState(() {}),
                            onComment: () => _showComments(post),
                          );
                        },
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ── MEMBER ID HERO CARD ─────────────────────────────────────────────────────

class _MemberIdHeroCard extends StatelessWidget {
  final bool isDark;
  final String fullName;
  final String memberId;
  final String department;
  final String spiritualLevel;
  final String startYear;
  final bool isActive;

  const _MemberIdHeroCard({
    required this.isDark,
    required this.fullName,
    required this.memberId,
    required this.department,
    required this.spiritualLevel,
    required this.startYear,
    required this.isActive,
  });

  @override
  Widget build(BuildContext context) {
    final topColor = isDark ? AppColors.darkSurface2 : AppColors.primaryColor;
    final bottomColor =
        isDark ? AppColors.darkSurface : AppColors.primaryDeep;
    final subtleLight = Colors.white.withValues(alpha: 0.72);

    return Container(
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
      child: Stack(
        children: [
          Positioned(
            right: -30,
            top: -30,
            child: Container(
              width: 130,
              height: 130,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    Colors.white.withValues(alpha: 0.12),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'የአባልነት መታወቂያ',
                      style: GoogleFonts.notoSansEthiopic(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: subtleLight,
                      ),
                    ),
                    InkWell(
                      borderRadius: BorderRadius.circular(99),
                      onTap: () {
                        if (memberId == '—') return;
                        Clipboard.setData(ClipboardData(text: memberId));
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('መለያ ቁጥር ተቀድቷል: $memberId'),
                            duration: const Duration(seconds: 2),
                          ),
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(99),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.22),
                          ),
                        ),
                        child: Text(
                          memberId,
                          style: const TextStyle(
                            fontFamily: 'monospace',
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                            letterSpacing: 0.4,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  fullName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.notoSerifEthiopic(
                    fontSize: 19,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                    height: 1.25,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  department,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.notoSansEthiopic(
                    fontSize: 12,
                    color: subtleLight,
                  ),
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.only(top: 12),
                  decoration: BoxDecoration(
                    border: Border(
                      top: BorderSide(
                        color: Colors.white.withValues(alpha: 0.14),
                      ),
                    ),
                  ),
                  child: Row(
                    children: [
                      _HeroStat(value: spiritualLevel, label: 'የትምህርት ደረጃ'),
                      _HeroStat(value: startYear, label: 'የገቡበት ዓመት'),
                      _HeroStat(
                        value: isActive ? 'ንቁ' : 'ያልነቃ',
                        label: 'የአባልነት ሁኔታ',
                      ),
                    ],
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

class _HeroStat extends StatelessWidget {
  final String value;
  final String label;

  const _HeroStat({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.notoSansEthiopic(
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.notoSansEthiopic(
              fontSize: 10,
              color: Colors.white.withValues(alpha: 0.72),
            ),
          ),
        ],
      ),
    );
  }
}

// ── QUICK ACTION TILE ───────────────────────────────────────────────────────

class _QuickActionTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color surface;
  final Color border;
  final Color iconBg;
  final Color iconColor;
  final Color labelColor;
  final VoidCallback onTap;

  const _QuickActionTile({
    required this.icon,
    required this.label,
    required this.surface,
    required this.border,
    required this.iconBg,
    required this.iconColor,
    required this.labelColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
        decoration: BoxDecoration(
          color: surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: border),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: iconBg,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, size: 18, color: iconColor),
            ),
            const SizedBox(height: 6),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.notoSansEthiopic(
                fontSize: 10.5,
                fontWeight: FontWeight.w600,
                color: labelColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── FILTER PILL ─────────────────────────────────────────────────────────────

class _FilterPill extends StatelessWidget {
  final String label;
  final bool selected;
  final Color primary;
  final Color onPrimary;
  final Color surface;
  final Color border;
  final Color textColor;
  final VoidCallback onTap;

  const _FilterPill({
    required this.label,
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
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? primary : surface,
          borderRadius: BorderRadius.circular(99),
          border: Border.all(color: selected ? primary : border),
        ),
        child: Text(
          label,
          style: GoogleFonts.notoSansEthiopic(
            fontSize: 11.5,
            fontWeight: FontWeight.w600,
            color: selected ? onPrimary : textColor,
          ),
        ),
      ),
    );
  }
}

// ── EDITORIAL FEED POST CARD ────────────────────────────────────────────────

class PostCard extends StatefulWidget {
  final UnifiedPost post;
  final VoidCallback onInteraction;
  final VoidCallback onComment;

  const PostCard({
    super.key,
    required this.post,
    required this.onInteraction,
    required this.onComment,
  });

  @override
  State<PostCard> createState() => _PostCardState();
}

class _PostCardState extends State<PostCard> {
  Future<void> _toggleLike() async {
    final prevLiked = widget.post.isLiked;
    final prevLikes = widget.post.likes;
    setState(() {
      widget.post.isLiked = !prevLiked;
      widget.post.likes += widget.post.isLiked ? 1 : -1;
    });
    final res = await PublicFeedService.togglePostLike(widget.post.id);
    if (res['success'] != true && mounted) {
      setState(() {
        widget.post.isLiked = prevLiked;
        widget.post.likes = prevLikes;
      });
    } else {
      widget.onInteraction();
    }
  }

  ({String label, IconData icon, Color fg, Color bg}) _badgeMeta(
    PostType type,
    bool isDark,
  ) {
    switch (type) {
      case PostType.event:
        final fg = isDark ? AppColors.infoDark : AppColors.infoLight;
        return (
          label: 'መርሐ ግብር',
          icon: Iconsax.calendar_1,
          fg: fg,
          bg: fg.withValues(alpha: isDark ? 0.16 : 0.11),
        );
      case PostType.announcement:
        final fg = isDark ? AppColors.warningDark : AppColors.warningLight;
        return (
          label: 'ማስታወቂያ',
          icon: Iconsax.notification,
          fg: fg,
          bg: fg.withValues(alpha: isDark ? 0.16 : 0.11),
        );
      case PostType.prayer:
        final fg = isDark ? AppColors.successDark : AppColors.successLight;
        return (
          label: 'ጸሎት',
          icon: Iconsax.heart,
          fg: fg,
          bg: fg.withValues(alpha: isDark ? 0.16 : 0.11),
        );
      case PostType.news:
        final fg = isDark ? AppColors.darkPrimary : AppColors.primaryColor;
        return (
          label: 'ዜና',
          icon: Iconsax.document_text,
          fg: fg,
          bg: isDark ? AppColors.darkPrimarySoft : AppColors.primarySoft,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface = isDark ? AppColors.darkSurface : AppColors.surfaceColor;
    final border = isDark ? AppColors.darkBorder : AppColors.borderColor;
    final textPrimary =
        isDark ? AppColors.textDarkPrimary : AppColors.textPrimary;
    final textSecondary =
        isDark ? AppColors.textDarkSecondary : AppColors.textSecondary;
    final danger = isDark ? AppColors.dangerDark : AppColors.dangerLight;
    final meta = _badgeMeta(widget.post.type, isDark);

    String dateText;
    try {
      dateText = EthiopianDate.fromGregorian(widget.post.date).toString();
    } catch (_) {
      dateText =
          '${widget.post.date.year}-${widget.post.date.month.toString().padLeft(2, '0')}-${widget.post.date.day.toString().padLeft(2, '0')}';
    }

    return InkWell(
      borderRadius: BorderRadius.circular(15),
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => PostDetailPage(post: widget.post)),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: surface,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: border),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Leading thumbnail or semantic icon tile
            if (widget.post.imageUrl != null &&
                widget.post.imageUrl!.isNotEmpty)
              ClipRRect(
                borderRadius: BorderRadius.circular(11),
                child: CachedNetworkImage(
                  imageUrl: widget.post.imageUrl!,
                  width: 54,
                  height: 54,
                  fit: BoxFit.cover,
                  errorWidget: (_, __, ___) => _IconBadge(meta: meta),
                ),
              )
            else
              _IconBadge(meta: meta),
            const SizedBox(width: 12),

            // Editorial text content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.post.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.notoSansEthiopic(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: textPrimary,
                      height: 1.35,
                    ),
                  ),
                  if (widget.post.description.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      widget.post.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.notoSansEthiopic(
                        fontSize: 12,
                        color: textSecondary,
                        height: 1.45,
                      ),
                    ),
                  ],
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: meta.bg,
                          borderRadius: BorderRadius.circular(99),
                        ),
                        child: Text(
                          meta.label,
                          style: GoogleFonts.notoSansEthiopic(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: meta.fg,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          dateText,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.notoSansEthiopic(
                            fontSize: 10.5,
                            color: textSecondary,
                          ),
                        ),
                      ),
                      InkWell(
                        borderRadius: BorderRadius.circular(8),
                        onTap: _toggleLike,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          child: Row(
                            children: [
                              Icon(
                                widget.post.isLiked
                                    ? Iconsax.heart5
                                    : Iconsax.heart,
                                size: 16,
                                color: widget.post.isLiked
                                    ? danger
                                    : textSecondary,
                              ),
                              if (widget.post.likes > 0) ...[
                                const SizedBox(width: 3),
                                Text(
                                  '${widget.post.likes}',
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
                        borderRadius: BorderRadius.circular(8),
                        onTap: widget.onComment,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Iconsax.message_text_1,
                                size: 16,
                                color: textSecondary,
                              ),
                              if (widget.post.commentCount > 0) ...[
                                const SizedBox(width: 3),
                                Text(
                                  '${widget.post.commentCount}',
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

class _IconBadge extends StatelessWidget {
  final ({String label, IconData icon, Color fg, Color bg}) meta;

  const _IconBadge({required this.meta});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 42,
      height: 42,
      decoration: BoxDecoration(
        color: meta.bg,
        borderRadius: BorderRadius.circular(11),
      ),
      child: Icon(meta.icon, size: 20, color: meta.fg),
    );
  }
}

// ── COMMENTS BOTTOM SHEET ───────────────────────────────────────────────────

class _CommentsSheet extends StatefulWidget {
  final UnifiedPost post;
  final ValueChanged<int> onCommentCountChanged;

  const _CommentsSheet({
    required this.post,
    required this.onCommentCountChanged,
  });

  @override
  State<_CommentsSheet> createState() => _CommentsSheetState();
}

class _CommentsSheetState extends State<_CommentsSheet> {
  final _controller = TextEditingController();
  List<Comment> _comments = [];
  bool _isLoading = true;
  bool _isPosting = false;

  @override
  void initState() {
    super.initState();
    _fetchComments();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _fetchComments() async {
    setState(() => _isLoading = true);
    final res = widget.post.isPrivate
        ? await PrivateFeedService.getPostComments(widget.post.id)
        : await PublicFeedService.getPostComments(widget.post.id);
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

  Future<void> _submitComment() async {
    final text = _controller.text.trim();
    if (text.isEmpty || _isPosting) return;
    setState(() => _isPosting = true);

    final res = widget.post.isPrivate
        ? await PrivateFeedService.createPostComment(widget.post.id, text)
        : await PublicFeedService.createPostComment(widget.post.id, text);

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
      widget.onCommentCountChanged(_comments.length);
    } else {
      setState(() => _isPosting = false);
      final l10n = AppLocalizations.of(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            res['message']?.toString() ??
                l10n?.commentsPostError ??
                'አስተያየት መላክ አልተቻለም',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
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
                    icon: Icon(Icons.close, color: textSecondary, size: 20),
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
                    onPressed: _isPosting ? null : _submitComment,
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
                        : const Icon(Iconsax.send_1, size: 18),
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
