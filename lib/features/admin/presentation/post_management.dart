import 'dart:developer' as developer;
import 'dart:typed_data';

import 'package:amde_haymanot_abalat_guday/core/constants/app_colors.dart';
import 'package:amde_haymanot_abalat_guday/core/network/refresh_service.dart';
import 'package:amde_haymanot_abalat_guday/core/providers/tenant_provider.dart';
import 'package:amde_haymanot_abalat_guday/core/providers/theme_provider.dart';
import 'package:amde_haymanot_abalat_guday/core/providers/user_provider.dart';
import 'package:amde_haymanot_abalat_guday/features/home/data/private_feed_service.dart';
import 'package:amde_haymanot_abalat_guday/features/home/data/public_feed_service.dart';
import 'package:amde_haymanot_abalat_guday/features/home/presentation/private_homepage.dart';
import 'package:amde_haymanot_abalat_guday/l10n/app_localizations.dart';
import 'package:amde_haymanot_abalat_guday/shared/widgets/admin_ux_helpers.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

class AdminPostManagementScreen extends StatefulWidget {
  final String? tenantId;
  final bool embedded;
  const AdminPostManagementScreen({
    super.key,
    this.tenantId,
    this.embedded = false,
  });

  @override
  State<AdminPostManagementScreen> createState() =>
      _AdminPostManagementScreenState();
}

class _AdminPostManagementScreenState extends State<AdminPostManagementScreen> {
  List<PrivatePost> _posts = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _triggerRefresh() {
    privateFeedRefresher.value++;
  }

  String? _resolveTenantId() {
    final tenantProvider = Provider.of<TenantProvider>(context, listen: false);
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    final candidates = [
      widget.tenantId,
      tenantProvider.currentTenant?.id,
      userProvider.userProfile?['tenant_id']?.toString(),
    ];
    for (final c in candidates) {
      if (c != null && c.trim().isNotEmpty) return c.trim();
    }
    return null;
  }

  String _postTypeLabel(PostType type) {
    switch (type) {
      case PostType.news:
        return 'ዜና';
      case PostType.announcement:
        return 'ማስታወቂያ';
      case PostType.event:
        return 'መርሐ ግብር';
      case PostType.prayer:
        return 'ጸሎት';
    }
  }

  Future<void> _loadData() async {
    if (!mounted) return;
    setState(() {
      _isLoading = true;
      _error = null;
    });

    final tenantId = _resolveTenantId();
    if (tenantId == null) {
      if (mounted) {
        setState(() {
          _error = 'የሰንበት ትምህርት ቤት መለያ አልተገኘም። እባክዎ ዳግም ይግቡ።';
          _isLoading = false;
        });
      }
      return;
    }

    try {
      final postsResult = await PrivateFeedService.getPrivatePosts(tenantId);
      if (!mounted) return;
      if (postsResult['success'] == true) {
        final dynamic rawData = postsResult['data'];
        List<dynamic> postsList = [];

        if (rawData is List) {
          postsList = rawData;
        } else if (rawData is Map && rawData['posts'] is List) {
          postsList = rawData['posts'];
        }

        setState(() {
          _posts = postsList.map((p) => PrivatePost.fromJson(p)).toList();
          _isLoading = false;
        });
      } else {
        throw Exception(postsResult['message'] ?? 'ጽሑፎችን መጫን አልተሳካም።');
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString().replaceAll('Exception: ', '');
        _isLoading = false;
      });
    }
  }

  Future<void> _deletePost(PrivatePost post) async {
    final confirmed = await AdminUxHelpers.confirmDelete(
      context,
      title: 'ጽሑፉ ይሰረዝ?',
      message: '"${post.title}" የተሰኘውን ጽሑፍ በቋሚነት ማጥፋት ይፈልጋሉ?',
      confirmLabel: 'አጥፋ',
    );
    if (!confirmed || !mounted) return;

    final result = await PrivateFeedService.deletePrivatePost(post.id);
    if (!mounted) return;
    final ok = result['success'] == true;
    AdminUxHelpers.showFeedback(
      context,
      message: ok
          ? 'ጽሑፉ በተሳካ ሁኔታ ተሰርዟል።'
          : (result['message']?.toString() ?? 'ጽሑፉን መሰረዝ አልተሳካም።'),
      isError: !ok,
    );
    if (ok) {
      _triggerRefresh();
      _loadData();
    }
  }

  void _showAddOrEditPostDialog({PrivatePost? post}) {
    final formKey = GlobalKey<FormState>();
    final isEditing = post != null;
    final titleController = TextEditingController(text: post?.title ?? '');
    final descriptionController =
        TextEditingController(text: post?.description ?? '');
    final imageUrlController =
        TextEditingController(text: post?.imageUrl ?? '');
    PostType selectedType = post?.type ?? PostType.news;
    bool isImportant = post?.isImportant ?? false;
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    final canManagePublicPosts = userProvider.canManagePublicPosts;
    bool isGlobalPost = false;

    bool isSubmitting = false;
    XFile? selectedImageXFile;
    Uint8List? selectedImageBytes;
    final picker = ImagePicker();

    final isDark =
        Provider.of<ThemeProvider>(context, listen: false).isDarkMode(context);
    final cardBg = isDark ? AppColors.darkSurface : AppColors.surfaceColor;
    final fieldBg = isDark ? AppColors.darkSurface2 : AppColors.backgroundColor;
    final border = isDark ? AppColors.darkBorder : AppColors.borderColor;
    final accent = isDark ? AppColors.darkPrimary : AppColors.primaryColor;
    final onAccent = isDark ? AppColors.darkOnPrimary : AppColors.onPrimary;
    final textPrimary =
        isDark ? AppColors.textDarkPrimary : AppColors.textPrimary;
    final textSecondary =
        isDark ? AppColors.textDarkSecondary : AppColors.textSecondary;
    final danger = isDark ? AppColors.dangerDark : AppColors.dangerLight;

    InputDecoration fieldDecoration(String label) => InputDecoration(
          labelText: label,
          labelStyle: GoogleFonts.notoSansEthiopic(
            fontSize: 13,
            color: textSecondary,
          ),
          filled: true,
          fillColor: fieldBg,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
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
            borderSide: BorderSide(color: accent, width: 1.4),
          ),
        );

    showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (BuildContext ctx, StateSetter setDialogState) {
            Future<void> pickImage(ImageSource source) async {
              final pickedFile = await picker.pickImage(
                source: source,
                imageQuality: 60,
                maxWidth: 1024,
              );
              if (pickedFile != null) {
                final bytes = await pickedFile.readAsBytes();
                setDialogState(() {
                  selectedImageXFile = pickedFile;
                  selectedImageBytes = bytes;
                  imageUrlController.clear();
                  developer.log(
                    'Selected Image Byte Length: ${bytes.length}',
                    name: 'PostManagement',
                  );
                });
              }
            }

            Future<void> handleSubmit() async {
              if (!formKey.currentState!.validate() || isSubmitting) return;
              final currentPost = post;
              setDialogState(() => isSubmitting = true);
              final Map<String, String> fields = {
                'title': titleController.text.trim(),
                'description': descriptionController.text.trim(),
                'type': selectedType.name,
                'isImportant': isImportant.toString(),
                'imageUrl': selectedImageXFile == null
                    ? imageUrlController.text.trim()
                    : '',
              };

              try {
                Map<String, dynamic> result;
                if (isEditing) {
                  if (selectedImageXFile != null) {
                    result = await PrivateFeedService.updatePostWithImage(
                      postId: currentPost!.id,
                      fields: fields,
                      file: selectedImageXFile!,
                      targetGroups: [],
                    );
                  } else {
                    final data = Map<String, dynamic>.from(fields);
                    data['targetGroups'] = [];
                    result = await PrivateFeedService.updatePrivatePost(
                      currentPost!.id,
                      data,
                    );
                  }
                } else {
                  if (isGlobalPost) {
                    if (selectedImageXFile != null) {
                      result =
                          await PublicFeedService.createPublicPostWithImage(
                        fields: fields,
                        file: selectedImageXFile!,
                      );
                    } else {
                      result = await PublicFeedService.createPublicPost(fields);
                    }
                  } else {
                    if (selectedImageXFile != null) {
                      result = await PrivateFeedService.createPostWithImage(
                        fields: fields,
                        file: selectedImageXFile!,
                        targetGroups: [],
                      );
                    } else {
                      final data = Map<String, dynamic>.from(fields);
                      data['targetGroups'] = [];
                      result = await PrivateFeedService.createPrivatePost(data);
                    }
                  }
                }

                if (!mounted) return;
                final ok = result['success'] == true;
                if (ok) {
                  _triggerRefresh();
                  if (dialogContext.mounted) {
                    Navigator.of(dialogContext).pop(true);
                  }
                  AdminUxHelpers.showFeedback(
                    context,
                    message: isEditing
                        ? 'ጽሑፉ በተሳካ ሁኔታ ተዘምኗል።'
                        : 'ጽሑፉ በተሳካ ሁኔታ ተለጥፏል።',
                  );
                } else {
                  AdminUxHelpers.showFeedback(
                    context,
                    message: result['message']?.toString() ?? 'ክንውኑ አልተሳካም።',
                    isError: true,
                  );
                }
              } catch (e) {
                if (mounted) {
                  AdminUxHelpers.showFeedback(
                    context,
                    message: 'ስህተት ተከስቷል፦ $e',
                    isError: true,
                  );
                }
              } finally {
                if (dialogContext.mounted) {
                  setDialogState(() => isSubmitting = false);
                }
              }
            }

            return AlertDialog(
              backgroundColor: cardBg,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
                side: BorderSide(color: border),
              ),
              title: Text(
                isEditing ? 'ጽሑፍ አስተካክል' : 'አዲስ ጽሑፍ ፍጠር',
                style: GoogleFonts.notoSerifEthiopic(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: textPrimary,
                ),
              ),
              content: SizedBox(
                width: double.maxFinite,
                child: Form(
                  key: formKey,
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (selectedImageBytes != null)
                          ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.memory(
                              selectedImageBytes!,
                              height: 145,
                              width: double.infinity,
                              fit: BoxFit.cover,
                            ),
                          )
                        else if (imageUrlController.text.isNotEmpty)
                          ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: CachedNetworkImage(
                              imageUrl: imageUrlController.text,
                              height: 145,
                              width: double.infinity,
                              fit: BoxFit.cover,
                            ),
                          ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                icon: Icon(Icons.photo_library_outlined,
                                    size: 18, color: accent),
                                label: Text(
                                  'ጋለሪ',
                                  style: GoogleFonts.notoSansEthiopic(
                                    fontSize: 12.5,
                                    color: textPrimary,
                                  ),
                                ),
                                style: OutlinedButton.styleFrom(
                                  side: BorderSide(color: border),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                                onPressed: () => pickImage(ImageSource.gallery),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: OutlinedButton.icon(
                                icon: Icon(Icons.photo_camera_outlined,
                                    size: 18, color: accent),
                                label: Text(
                                  'ካሜራ',
                                  style: GoogleFonts.notoSansEthiopic(
                                    fontSize: 12.5,
                                    color: textPrimary,
                                  ),
                                ),
                                style: OutlinedButton.styleFrom(
                                  side: BorderSide(color: border),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                                onPressed: () => pickImage(ImageSource.camera),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        TextFormField(
                          controller: titleController,
                          style: GoogleFonts.notoSansEthiopic(
                            fontSize: 13.5,
                            color: textPrimary,
                          ),
                          decoration: fieldDecoration('ርዕስ *'),
                          validator: (v) =>
                              (v == null || v.trim().isEmpty) ? 'ርዕስ ያስፈልጋል' : null,
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: descriptionController,
                          style: GoogleFonts.notoSansEthiopic(
                            fontSize: 13.5,
                            color: textPrimary,
                          ),
                          decoration: fieldDecoration('ዝርዝር *'),
                          maxLines: 4,
                          validator: (v) => (v == null || v.trim().isEmpty)
                              ? 'ዝርዝር ያስፈልጋል'
                              : null,
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: imageUrlController,
                          enabled: selectedImageXFile == null,
                          style: GoogleFonts.notoSansEthiopic(
                            fontSize: 13,
                            color: textPrimary,
                          ),
                          decoration: fieldDecoration('ወይም የምስል ሊንክ ያስገቡ'),
                        ),
                        const SizedBox(height: 12),
                        DropdownButtonFormField<PostType>(
                          initialValue: selectedType,
                          isExpanded: true,
                          dropdownColor: cardBg,
                          style: GoogleFonts.notoSansEthiopic(
                            fontSize: 13.5,
                            color: textPrimary,
                          ),
                          decoration: fieldDecoration('የጽሑፍ ዓይነት'),
                          items: PostType.values
                              .map(
                                (type) => DropdownMenuItem(
                                  value: type,
                                  child: Text(
                                    _postTypeLabel(type),
                                    overflow: TextOverflow.ellipsis,
                                    style: GoogleFonts.notoSansEthiopic(
                                      color: textPrimary,
                                    ),
                                  ),
                                ),
                              )
                              .toList(),
                          onChanged: (val) => setDialogState(
                            () => selectedType = val ?? PostType.news,
                          ),
                        ),
                        const SizedBox(height: 10),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(
                            'አስፈላጊ ጽሑፍ',
                            style: GoogleFonts.notoSansEthiopic(
                              fontSize: 13.5,
                              color: textPrimary,
                            ),
                          ),
                          value: isImportant,
                          activeThumbColor: accent,
                          onChanged: (val) =>
                              setDialogState(() => isImportant = val),
                        ),
                        Divider(height: 24, color: border),
                        Text(
                          AppLocalizations.of(context)!.postScopeSelection,
                          style: GoogleFonts.notoSansEthiopic(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: textPrimary,
                          ),
                        ),
                        const SizedBox(height: 6),
                        RadioListTile<bool>(
                          contentPadding: EdgeInsets.zero,
                          dense: true,
                          title: Text(
                            AppLocalizations.of(context)!.postScopeMySchoolOnly,
                            style: GoogleFonts.notoSansEthiopic(
                              fontSize: 13,
                              color: textPrimary,
                            ),
                          ),
                          value: false,
                          // ignore: deprecated_member_use
                          groupValue: isGlobalPost,
                          // ignore: deprecated_member_use
                          onChanged: isEditing
                              ? null
                              : (val) =>
                                  setDialogState(() => isGlobalPost = val!),
                        ),
                        RadioListTile<bool>(
                          contentPadding: EdgeInsets.zero,
                          dense: true,
                          title: Text(
                            AppLocalizations.of(context)!.postScopeAllSchools,
                            style: GoogleFonts.notoSansEthiopic(
                              fontSize: 13,
                              color: textPrimary,
                            ),
                          ),
                          value: true,
                          // ignore: deprecated_member_use
                          groupValue: isGlobalPost,
                          // ignore: deprecated_member_use
                          onChanged: (isEditing || !canManagePublicPosts)
                              ? null
                              : (val) =>
                                  setDialogState(() => isGlobalPost = val!),
                          subtitle: !canManagePublicPosts
                              ? Text(
                                  'ከፍተኛ ፈቃድ ያስፈልጋል',
                                  style: GoogleFonts.notoSansEthiopic(
                                    fontSize: 11,
                                    color: danger,
                                  ),
                                )
                              : null,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  child: Text(
                    'ተወው',
                    style: GoogleFonts.notoSansEthiopic(
                      color: textSecondary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                FilledButton(
                  onPressed: isSubmitting ? null : handleSubmit,
                  style: FilledButton.styleFrom(
                    backgroundColor: accent,
                    foregroundColor: onAccent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: isSubmitting
                      ? SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: onAccent,
                          ),
                        )
                      : Text(
                          isEditing ? 'አዘምን' : 'ለጥፍ',
                          style: GoogleFonts.notoSansEthiopic(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                ),
              ],
            );
          },
        );
      },
    ).then((result) {
      if (result == true) _loadData();
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.watch<ThemeProvider>().isDarkMode(context);
    final bg = isDark ? AppColors.darkBackground : AppColors.backgroundColor;
    final cardBg = isDark ? AppColors.darkSurface : AppColors.surfaceColor;
    final border = isDark ? AppColors.darkBorder : AppColors.borderColor;
    final accent = isDark ? AppColors.darkPrimary : AppColors.primaryColor;
    final onAccent = isDark ? AppColors.darkOnPrimary : AppColors.onPrimary;
    final textPrimary =
        isDark ? AppColors.textDarkPrimary : AppColors.textPrimary;
    final textSecondary =
        isDark ? AppColors.textDarkSecondary : AppColors.textSecondary;
    final danger = isDark ? AppColors.dangerDark : AppColors.dangerLight;

    return Scaffold(
      backgroundColor: bg,
      appBar: widget.embedded
          ? null
          : AppBar(
              backgroundColor: bg,
              surfaceTintColor: Colors.transparent,
              elevation: 0,
              iconTheme: IconThemeData(color: textPrimary),
              title: Text(
                'የማህበረሰብ ጽሑፎች',
                style: GoogleFonts.notoSerifEthiopic(
                  fontWeight: FontWeight.w700,
                  fontSize: 18,
                  color: textPrimary,
                ),
              ),
              actions: [
                IconButton(
                  tooltip: 'አድስ',
                  onPressed: _loadData,
                  icon: Icon(Icons.refresh_rounded, color: textPrimary),
                ),
                IconButton(
                  tooltip: 'አዲስ ጽሑፍ ፍጠር',
                  onPressed: () => _showAddOrEditPostDialog(),
                  icon: Icon(Icons.add_box_outlined, color: accent),
                ),
              ],
              bottom: PreferredSize(
                preferredSize: const Size.fromHeight(1),
                child: Divider(height: 1, thickness: 1, color: border),
              ),
            ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'post-management-fab',
        onPressed: () => _showAddOrEditPostDialog(),
        backgroundColor: accent,
        foregroundColor: onAccent,
        icon: const Icon(Icons.post_add_rounded),
        label: Text(
          'አዲስ ጽሑፍ',
          style: GoogleFonts.notoSansEthiopic(fontWeight: FontWeight.w700),
        ),
      ),
      body: _buildBody(
        isDark: isDark,
        cardBg: cardBg,
        border: border,
        accent: accent,
        onAccent: onAccent,
        textPrimary: textPrimary,
        textSecondary: textSecondary,
        danger: danger,
      ),
    );
  }

  Widget _buildBody({
    required bool isDark,
    required Color cardBg,
    required Color border,
    required Color accent,
    required Color onAccent,
    required Color textPrimary,
    required Color textSecondary,
    required Color danger,
  }) {
    if (_isLoading) {
      return Center(child: CircularProgressIndicator(color: accent));
    }
    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.error_outline_rounded, color: danger, size: 46),
              const SizedBox(height: 14),
              Text(
                'ጽሑፎችን መጫን አልተሳካም',
                style: GoogleFonts.notoSerifEthiopic(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                _error!,
                style: GoogleFonts.notoSansEthiopic(
                  fontSize: 13.5,
                  color: textSecondary,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              FilledButton.icon(
                icon: const Icon(Icons.refresh_rounded, size: 18),
                label: Text(
                  'እንደገና ሞክር',
                  style: GoogleFonts.notoSansEthiopic(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                style: FilledButton.styleFrom(
                  backgroundColor: accent,
                  foregroundColor: onAccent,
                ),
                onPressed: _loadData,
              ),
            ],
          ),
        ),
      );
    }
    if (_posts.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.article_outlined, size: 52, color: textSecondary),
              const SizedBox(height: 14),
              Text(
                'ምንም ጽሑፍ አልተገኘም',
                style: GoogleFonts.notoSerifEthiopic(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'ከታች ያለውን «አዲስ ጽሑፍ» ቁልፍ በመጫን የመጀመሪያውን ጽሑፍ ይፍጠሩ።',
                textAlign: TextAlign.center,
                style: GoogleFonts.notoSansEthiopic(
                  fontSize: 13,
                  color: textSecondary,
                ),
              ),
            ],
          ),
        ),
      );
    }
    return RefreshIndicator(
      onRefresh: _loadData,
      color: accent,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 96),
            itemCount: _posts.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final post = _posts[index];
              final hasImage =
                  post.imageUrl != null && post.imageUrl!.trim().isNotEmpty;
              return Container(
                decoration: BoxDecoration(
                  color: cardBg,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: border),
                ),
                child: ListTile(
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  leading: CircleAvatar(
                    backgroundColor:
                        accent.withValues(alpha: isDark ? 0.16 : 0.10),
                    backgroundImage: hasImage
                        ? CachedNetworkImageProvider(post.imageUrl!)
                        : null,
                    child: !hasImage
                        ? Icon(Icons.article_outlined, color: accent, size: 20)
                        : null,
                  ),
                  title: Text(
                    post.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.notoSansEthiopic(
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                      color: textPrimary,
                    ),
                  ),
                  subtitle: Text(
                    post.author,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.notoSansEthiopic(
                      fontSize: 12.5,
                      color: textSecondary,
                    ),
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        tooltip: 'አስተካክል',
                        icon: Icon(Icons.edit_outlined, color: accent),
                        onPressed: () => _showAddOrEditPostDialog(post: post),
                      ),
                      IconButton(
                        tooltip: 'አጥፋ',
                        icon: Icon(Icons.delete_outline_rounded, color: danger),
                        onPressed: () => _deletePost(post),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
