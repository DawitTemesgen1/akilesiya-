import 'package:amde_haymanot_abalat_guday/core/constants/app_colors.dart';
import 'package:amde_haymanot_abalat_guday/core/providers/theme_provider.dart';
import 'package:amde_haymanot_abalat_guday/core/providers/user_provider.dart';
import 'package:amde_haymanot_abalat_guday/features/home/data/private_feed_service.dart';
import 'package:amde_haymanot_abalat_guday/features/home/data/public_feed_service.dart';
import 'package:amde_haymanot_abalat_guday/features/home/presentation/homepage.dart';
import 'package:amde_haymanot_abalat_guday/l10n/app_localizations.dart';
import 'package:amde_haymanot_abalat_guday/shared/models/comment.dart';
import 'package:amde_haymanot_abalat_guday/shared/models/etcalendar.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

class PostDetailPage extends StatefulWidget {
  final UnifiedPost post;

  const PostDetailPage({super.key, required this.post});

  @override
  State<PostDetailPage> createState() => _PostDetailPageState();
}

class _PostDetailPageState extends State<PostDetailPage> {
  late bool _isLiked;
  late int _likes;
  late int _commentCount;

  @override
  void initState() {
    super.initState();
    _isLiked = widget.post.isLiked;
    _likes = widget.post.likes;
    _commentCount = widget.post.commentCount;
  }

  Future<void> _toggleLike() async {
    HapticFeedback.lightImpact();
    final prevLiked = _isLiked;
    final prevLikes = _likes;
    setState(() {
      _isLiked = !_isLiked;
      _likes += _isLiked ? 1 : -1;
      widget.post.isLiked = _isLiked;
      widget.post.likes = _likes;
    });

    final res = await PublicFeedService.togglePostLike(widget.post.id);
    if (res['success'] != true && mounted) {
      setState(() {
        _isLiked = prevLiked;
        _likes = prevLikes;
        widget.post.isLiked = prevLiked;
        widget.post.likes = prevLikes;
      });
    }
  }

  void _sharePost() {
    HapticFeedback.lightImpact();
    final l10n = AppLocalizations.of(context)!;
    SharePlus.instance.share(
      ShareParams(
        text: l10n.postShareMessage(widget.post.description, widget.post.title),
        subject: widget.post.title,
      ),
    );
  }

  void _showCommentsSheet() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _PostCommentsSheet(
        post: widget.post,
        onCommentCountChanged: (count) {
          if (mounted) {
            setState(() {
              _commentCount = count;
              widget.post.commentCount = count;
            });
          }
        },
      ),
    );
  }

  ({String label, IconData icon, Color fg, Color bg}) _typeMeta(
    PostType type,
    bool isDark,
  ) {
    switch (type) {
      case PostType.event:
        final fg = isDark ? AppColors.infoDark : AppColors.infoLight;
        return (
          label: 'መርሐ ግብር',
          icon: Icons.event_rounded,
          fg: fg,
          bg: fg.withValues(alpha: isDark ? 0.16 : 0.11),
        );
      case PostType.announcement:
        final fg = isDark ? AppColors.warningDark : AppColors.warningLight;
        return (
          label: 'ማስታወቂያ',
          icon: Icons.campaign_rounded,
          fg: fg,
          bg: fg.withValues(alpha: isDark ? 0.16 : 0.11),
        );
      case PostType.prayer:
        final fg = isDark ? AppColors.successDark : AppColors.successLight;
        return (
          label: 'ጸሎት',
          icon: Icons.volunteer_activism_rounded,
          fg: fg,
          bg: fg.withValues(alpha: isDark ? 0.16 : 0.11),
        );
      case PostType.news:
        final fg = isDark ? AppColors.darkPrimary : AppColors.primaryColor;
        return (
          label: 'ዜና',
          icon: Icons.article_outlined,
          fg: fg,
          bg: isDark ? AppColors.darkPrimarySoft : AppColors.primarySoft,
        );
    }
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
    final primarySoft =
        isDark ? AppColors.darkPrimarySoft : AppColors.primarySoft;
    final textPrimary =
        isDark ? AppColors.textDarkPrimary : AppColors.textPrimary;
    final textSecondary =
        isDark ? AppColors.textDarkSecondary : AppColors.textSecondary;
    final gold = isDark ? AppColors.accentDark : AppColors.accentColor;
    final danger = isDark ? AppColors.dangerDark : AppColors.dangerLight;

    final hasImage =
        widget.post.imageUrl != null && widget.post.imageUrl!.trim().isNotEmpty;
    final hasAvatar = widget.post.authorAvatar != null &&
        widget.post.authorAvatar!.trim().isNotEmpty;
    final authorName = widget.post.author.trim().isNotEmpty
        ? widget.post.author.trim()
        : 'የሰንበት ት/ቤት ጽ/ቤት';
    final authorInitial = authorName.characters.first.toUpperCase();
    final meta = _typeMeta(widget.post.type, isDark);

    String dateLine;
    try {
      dateLine =
          '${EthiopianDate.fromGregorian(widget.post.date)} · ${DateFormat.jm().format(widget.post.date)}';
    } catch (_) {
      dateLine = DateFormat.yMMMd().add_jm().format(widget.post.date);
    }

    return Scaffold(
      backgroundColor: bgColor,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverAppBar(
            expandedHeight: hasImage ? 280 : 0,
            pinned: true,
            stretch: hasImage,
            backgroundColor: hasImage
                ? (isDark ? AppColors.darkSurface : AppColors.primaryColor)
                : bgColor,
            surfaceTintColor: Colors.transparent,
            elevation: 0,
            leading: Padding(
              padding: const EdgeInsets.all(8),
              child: IconButton(
                style: IconButton.styleFrom(
                  backgroundColor: hasImage
                      ? Colors.black.withValues(alpha: 0.42)
                      : surface,
                  side: hasImage ? null : BorderSide(color: border),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(11),
                  ),
                ),
                icon: Icon(
                  Icons.arrow_back_rounded,
                  size: 20,
                  color: hasImage ? Colors.white : textPrimary,
                ),
                onPressed: () => Navigator.pop(context),
              ),
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.all(8),
                child: IconButton(
                  style: IconButton.styleFrom(
                    backgroundColor: hasImage
                        ? Colors.black.withValues(alpha: 0.42)
                        : surface,
                    side: hasImage ? null : BorderSide(color: border),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(11),
                    ),
                  ),
                  icon: Icon(
                    Icons.share_rounded,
                    size: 19,
                    color: hasImage ? Colors.white : textPrimary,
                  ),
                  onPressed: _sharePost,
                ),
              ),
            ],
            flexibleSpace: hasImage
                ? FlexibleSpaceBar(
                    background: Hero(
                      tag: 'post_image_${widget.post.id}',
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          CachedNetworkImage(
                            imageUrl: widget.post.imageUrl!,
                            fit: BoxFit.cover,
                            placeholder: (_, __) => Container(color: surface),
                            errorWidget: (_, __, ___) => Container(
                              color: surface,
                              alignment: Alignment.center,
                              child: Icon(
                                Icons.image_not_supported_outlined,
                                size: 42,
                                color: textSecondary,
                              ),
                            ),
                          ),
                          const DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  Colors.black45,
                                  Colors.transparent,
                                  Colors.black54,
                                ],
                                stops: [0.0, 0.45, 1.0],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                : null,
          ),
          SliverToBoxAdapter(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 680),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 32),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Safe Wrapping Badges
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          _BadgePill(
                            icon: meta.icon,
                            label: meta.label,
                            fg: meta.fg,
                            bg: meta.bg,
                          ),
                          if (widget.post.isPrivate)
                            _BadgePill(
                              icon: Icons.lock_outline_rounded,
                              label: widget.post.tenantName?.isNotEmpty == true
                                  ? widget.post.tenantName!
                                  : 'ውስጣዊ',
                              fg: gold,
                              bg: gold.withValues(alpha: isDark ? 0.16 : 0.12),
                            ),
                          if (widget.post.isImportant)
                            _BadgePill(
                              icon: Icons.priority_high_rounded,
                              label: l10n.postImportant,
                              fg: danger,
                              bg: danger.withValues(
                                alpha: isDark ? 0.16 : 0.11,
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 14),

                      // Ceremonial Ge'ez Serif Title
                      Text(
                        widget.post.title,
                        style: GoogleFonts.notoSerifEthiopic(
                          fontSize: 23,
                          fontWeight: FontWeight.w700,
                          color: textPrimary,
                          height: 1.3,
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Author & Timestamp Row
                      Row(
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            padding: const EdgeInsets.all(2),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: gold.withValues(alpha: 0.7),
                                width: 1.5,
                              ),
                            ),
                            child: CircleAvatar(
                              backgroundColor: primarySoft,
                              backgroundImage: hasAvatar
                                  ? CachedNetworkImageProvider(
                                      widget.post.authorAvatar!,
                                    )
                                  : null,
                              child: !hasAvatar
                                  ? Text(
                                      authorInitial,
                                      style: GoogleFonts.notoSerifEthiopic(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w700,
                                        color: primary,
                                      ),
                                    )
                                  : null,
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
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  dateLine,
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
                        ],
                      ),

                      // Event Details Card
                      if (widget.post.type == PostType.event &&
                          widget.post.eventDate != null) ...[
                        const SizedBox(height: 18),
                        _EventInfoCard(
                          eventDate: widget.post.eventDate!,
                          location: widget.post.location,
                          surface: surface,
                          border: border,
                          primary: primary,
                          primarySoft: primarySoft,
                          textPrimary: textPrimary,
                          textSecondary: textSecondary,
                        ),
                      ],

                      const SizedBox(height: 18),

                      // Post Body Card
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: surface,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: border),
                        ),
                        child: SelectableText(
                          widget.post.description,
                          style: GoogleFonts.notoSansEthiopic(
                            fontSize: 15,
                            color: textPrimary,
                            height: 1.75,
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

      // Clean, Overflow-Proof Anchored Bottom Action Bar
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: surface,
          border: Border(top: BorderSide(color: border)),
        ),
        child: SafeArea(
          top: false,
          child: Center(
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 680),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: _toggleLike,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 11,
                          ),
                          decoration: BoxDecoration(
                            color: _isLiked
                                ? danger.withValues(
                                    alpha: isDark ? 0.16 : 0.11,
                                  )
                                : (isDark
                                    ? AppColors.darkSurface2
                                    : AppColors.surfaceMuted),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                _isLiked
                                    ? Icons.favorite_rounded
                                    : Icons.favorite_border_rounded,
                                size: 19,
                                color: _isLiked ? danger : textPrimary,
                              ),
                              const SizedBox(width: 6),
                              Flexible(
                                child: Text(
                                  '${_isLiked ? l10n.postLikedAction : l10n.postLikeAction} ($_likes)',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.notoSansEthiopic(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: _isLiked ? danger : textPrimary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: _showCommentsSheet,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 11,
                          ),
                          decoration: BoxDecoration(
                            color: primarySoft,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.chat_bubble_outline_rounded,
                                size: 18,
                                color: primary,
                              ),
                              const SizedBox(width: 6),
                              Flexible(
                                child: Text(
                                  '${l10n.postCommentAction} ($_commentCount)',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.notoSansEthiopic(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: primary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BadgePill extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color fg;
  final Color bg;

  const _BadgePill({
    required this.icon,
    required this.label,
    required this.fg,
    required this.bg,
  });

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 220),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(99),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: fg),
            const SizedBox(width: 5),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.notoSansEthiopic(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: fg,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EventInfoCard extends StatelessWidget {
  final DateTime eventDate;
  final String location;
  final Color surface;
  final Color border;
  final Color primary;
  final Color primarySoft;
  final Color textPrimary;
  final Color textSecondary;

  const _EventInfoCard({
    required this.eventDate,
    required this.location,
    required this.surface,
    required this.border,
    required this.primary,
    required this.primarySoft,
    required this.textPrimary,
    required this.textSecondary,
  });

  @override
  Widget build(BuildContext context) {
    String etDate;
    try {
      etDate =
          '${EthiopianDate.fromGregorian(eventDate)} · ${DateFormat.jm().format(eventDate)}';
    } catch (_) {
      etDate = DateFormat.yMMMd().add_jm().format(eventDate);
    }

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: border),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: primarySoft,
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Icon(Icons.event_rounded, size: 18, color: primary),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'የመርሐ ግብሩ ቀን',
                      style: GoogleFonts.notoSansEthiopic(
                        fontSize: 11,
                        color: textSecondary,
                      ),
                    ),
                    Text(
                      etDate,
                      style: GoogleFonts.notoSansEthiopic(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (location.trim().isNotEmpty) ...[
            Divider(height: 20, color: border),
            Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: primarySoft,
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: Icon(
                    Icons.location_on_outlined,
                    size: 18,
                    color: primary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'ቦታ',
                        style: GoogleFonts.notoSansEthiopic(
                          fontSize: 11,
                          color: textSecondary,
                        ),
                      ),
                      Text(
                        location,
                        style: GoogleFonts.notoSansEthiopic(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          color: textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

// ── POST COMMENTS SHEET ─────────────────────────────────────────────────────

class _PostCommentsSheet extends StatefulWidget {
  final UnifiedPost post;
  final ValueChanged<int> onCommentCountChanged;

  const _PostCommentsSheet({
    required this.post,
    required this.onCommentCountChanged,
  });

  @override
  State<_PostCommentsSheet> createState() => _PostCommentsSheetState();
}

class _PostCommentsSheetState extends State<_PostCommentsSheet> {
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
    }
  }

  Future<void> _deleteComment(Comment comment) async {
    final res = widget.post.isPrivate
        ? await PrivateFeedService.deletePostComment(comment.id)
        : await PublicFeedService.deletePostComment(comment.id);
    if (!mounted) return;
    if (res['success'] == true) {
      setState(() => _comments.removeWhere((c) => c.id == comment.id));
      widget.onCommentCountChanged(_comments.length);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.watch<ThemeProvider>().isDarkMode(context);
    final currentUserId =
        context.watch<UserProvider>().userProfile?['id']?.toString();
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
    final danger = isDark ? AppColors.dangerDark : AppColors.dangerLight;

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Container(
        height: MediaQuery.of(context).size.height * 0.68,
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
              padding: const EdgeInsets.fromLTRB(18, 12, 12, 10),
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
                              const SizedBox(height: 14),
                          itemBuilder: (_, i) {
                            final c = _comments[i];
                            final isOwner = currentUserId != null &&
                                c.userId == currentUserId;
                            return Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                CircleAvatar(
                                  radius: 16,
                                  backgroundColor: primarySoft,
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
                                          fontSize: 13,
                                          color: textSecondary,
                                          height: 1.45,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                if (isOwner)
                                  IconButton(
                                    onPressed: () => _deleteComment(c),
                                    icon: Icon(
                                      Icons.delete_outline_rounded,
                                      size: 18,
                                      color: danger,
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
