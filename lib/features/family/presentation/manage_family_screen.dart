// lib/features/family/presentation/manage_family_screen.dart

import 'package:amde_haymanot_abalat_guday/core/constants/app_colors.dart';
import 'package:amde_haymanot_abalat_guday/core/providers/theme_provider.dart';
import 'package:amde_haymanot_abalat_guday/features/admin/data/admin_services.dart';
import 'package:amde_haymanot_abalat_guday/features/family/data/family_service.dart';
import 'package:amde_haymanot_abalat_guday/shared/widgets/admin_ux_helpers.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

class LinkUser {
  final String id;
  final String name;
  LinkUser({required this.id, required this.name});

  @override
  String toString() => name;
}

class ManageFamilyLinksScreen extends StatefulWidget {
  const ManageFamilyLinksScreen({super.key});

  @override
  State<ManageFamilyLinksScreen> createState() =>
      _ManageFamilyLinksScreenState();
}

class _ManageFamilyLinksScreenState extends State<ManageFamilyLinksScreen> {
  bool _isLoading = true;
  List<dynamic> _links = [];
  List<LinkUser> _allUsers = [];

  @override
  void initState() {
    super.initState();
    _fetchInitialData();
  }

  Future<void> _fetchInitialData() async {
    setState(() => _isLoading = true);
    try {
      final results = await Future.wait([
        FamilyService.getAllFamilyLinks(),
        AdminService.getAllUsers(),
      ]);
      final linksResult = results[0];
      final usersResult = results[1];

      if (!mounted) return;
      if (linksResult['success'] == true && usersResult['success'] == true) {
        setState(() {
          _links = List<dynamic>.from(linksResult['data'] ?? []);
          _allUsers = (usersResult['data'] as List? ?? [])
              .map(
                (u) => LinkUser(
                  id: u['id'].toString(),
                  name: u['full_name']?.toString() ?? 'ያልታወቀ',
                ),
              )
              .toList();
          _isLoading = false;
        });
      } else {
        throw Exception(
          linksResult['message'] ??
              usersResult['message'] ??
              'መረጃ መጫን አልተሳካም',
        );
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      AdminUxHelpers.showFeedback(
        context,
        message: 'መረጃ መጫን አልተሳካም፦ $e',
        isError: true,
      );
    }
  }

  Future<void> _handleDeleteLink(Map<String, dynamic> link) async {
    final parentName = link['parent_name']?.toString() ?? 'ወላጅ';
    final studentName = link['student_name']?.toString() ?? 'ተማሪ';

    final confirmed = await AdminUxHelpers.confirmDelete(
      context,
      title: 'የቤተሰብ ትስስር ይሰረዝ?',
      message: 'በ "$parentName" እና "$studentName" መካከል ያለውን የቤተሰብ ትስስር ማስወገድ ይፈልጋሉ?',
      confirmLabel: 'አስወግድ',
      icon: Icons.link_off_rounded,
    );
    if (!confirmed || !mounted) return;

    final result = await FamilyService.deleteFamilyLink(link['id']);
    if (!mounted) return;

    final ok = result['success'] == true;
    AdminUxHelpers.showFeedback(
      context,
      message: ok
          ? 'የቤተሰብ ትስስር በተሳካ ሁኔታ ተወግዷል።'
          : (result['message']?.toString() ?? 'ትስስሩን ማስወገድ አልተሳካም።'),
      isError: !ok,
    );
    if (ok) {
      _fetchInitialData();
    }
  }

  void _showAddLinkSheet() {
    LinkUser? selectedParent;
    LinkUser? selectedStudent;
    bool attemptedSubmit = false;
    bool isSubmitting = false;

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

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: cardBg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (sheetCtx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return SafeArea(
              top: false,
              child: Padding(
                padding: EdgeInsets.only(
                  left: 20,
                  right: 20,
                  top: 12,
                  bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
                ),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Center(
                        child: Container(
                          width: 40,
                          height: 4,
                          decoration: BoxDecoration(
                            color: border,
                            borderRadius: BorderRadius.circular(999),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Icon(Icons.family_restroom_rounded,
                              color: accent, size: 22),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'አዲስ የቤተሰብ ትስስር ይፍጠሩ',
                              style: GoogleFonts.notoSerifEthiopic(
                                fontSize: 17,
                                fontWeight: FontWeight.w700,
                                color: textPrimary,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      Text(
                        'ወላጅ',
                        style: GoogleFonts.notoSansEthiopic(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: textPrimary,
                        ),
                      ),
                      const SizedBox(height: 6),
                      InkWell(
                        onTap: isSubmitting
                            ? null
                            : () async {
                                final result = await _showUserSelectionDialog(
                                  _allUsers,
                                  'ወላጅ ይምረጡ',
                                );
                                if (result != null) {
                                  setModalState(() => selectedParent = result);
                                }
                              },
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 14),
                          decoration: BoxDecoration(
                            color: fieldBg,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: attemptedSubmit && selectedParent == null
                                  ? danger
                                  : border,
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.person_outline_rounded,
                                  size: 20, color: textSecondary),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  selectedParent?.name ?? 'ወላጅ ይምረጡ...',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.notoSansEthiopic(
                                    fontSize: 13.5,
                                    color: selectedParent != null
                                        ? textPrimary
                                        : textSecondary,
                                  ),
                                ),
                              ),
                              Icon(Icons.keyboard_arrow_down_rounded,
                                  color: textSecondary),
                            ],
                          ),
                        ),
                      ),
                      if (attemptedSubmit && selectedParent == null)
                        Padding(
                          padding: const EdgeInsets.only(top: 6, left: 4),
                          child: Text(
                            'እባክዎ ወላጅ ይምረጡ',
                            style: GoogleFonts.notoSansEthiopic(
                              color: danger,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      const SizedBox(height: 16),
                      Text(
                        'ተማሪ',
                        style: GoogleFonts.notoSansEthiopic(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: textPrimary,
                        ),
                      ),
                      const SizedBox(height: 6),
                      InkWell(
                        onTap: isSubmitting
                            ? null
                            : () async {
                                final result = await _showUserSelectionDialog(
                                  _allUsers,
                                  'ተማሪ ይምረጡ',
                                );
                                if (result != null) {
                                  setModalState(() => selectedStudent = result);
                                }
                              },
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 14),
                          decoration: BoxDecoration(
                            color: fieldBg,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: attemptedSubmit && selectedStudent == null
                                  ? danger
                                  : border,
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.school_outlined,
                                  size: 20, color: textSecondary),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  selectedStudent?.name ?? 'ተማሪ ይምረጡ...',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.notoSansEthiopic(
                                    fontSize: 13.5,
                                    color: selectedStudent != null
                                        ? textPrimary
                                        : textSecondary,
                                  ),
                                ),
                              ),
                              Icon(Icons.keyboard_arrow_down_rounded,
                                  color: textSecondary),
                            ],
                          ),
                        ),
                      ),
                      if (attemptedSubmit && selectedStudent == null)
                        Padding(
                          padding: const EdgeInsets.only(top: 6, left: 4),
                          child: Text(
                            'እባክዎ ተማሪ ይምረጡ',
                            style: GoogleFonts.notoSansEthiopic(
                              color: danger,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      const SizedBox(height: 22),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: isSubmitting
                                  ? null
                                  : () => Navigator.of(sheetCtx).pop(),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: textPrimary,
                                side: BorderSide(color: border),
                                padding:
                                    const EdgeInsets.symmetric(vertical: 14),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: Text(
                                'ተወው',
                                style: GoogleFonts.notoSansEthiopic(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            flex: 2,
                            child: FilledButton.icon(
                              onPressed: isSubmitting
                                  ? null
                                  : () async {
                                      if (selectedParent == null ||
                                          selectedStudent == null) {
                                        setModalState(
                                            () => attemptedSubmit = true);
                                        return;
                                      }
                                      if (selectedParent!.id ==
                                          selectedStudent!.id) {
                                        AdminUxHelpers.showFeedback(
                                          context,
                                          message:
                                              'ወላጅ እና ተማሪ አንድ ሰው መሆን አይችሉም።',
                                          isError: true,
                                        );
                                        return;
                                      }

                                      setModalState(() => isSubmitting = true);
                                      final result =
                                          await FamilyService.createFamilyLink(
                                        parentUserId: selectedParent!.id,
                                        studentUserId: selectedStudent!.id,
                                      );
                                      if (!mounted) return;

                                      final ok = result['success'] == true;
                                      if (ok) {
                                        Navigator.of(sheetCtx).pop();
                                        AdminUxHelpers.showFeedback(
                                          context,
                                          message:
                                              'የቤተሰብ ትስስር በተሳካ ሁኔታ ተፈጥሯል።',
                                        );
                                        _fetchInitialData();
                                      } else {
                                        setModalState(
                                            () => isSubmitting = false);
                                        AdminUxHelpers.showFeedback(
                                          context,
                                          message: result['message']
                                                  ?.toString() ??
                                              'ትስስሩን መፍጠር አልተሳካም።',
                                          isError: true,
                                        );
                                      }
                                    },
                              icon: isSubmitting
                                  ? SizedBox(
                                      width: 16,
                                      height: 16,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: onAccent,
                                      ),
                                    )
                                  : const Icon(Icons.link_rounded, size: 19),
                              label: Text(
                                isSubmitting ? 'በመፍጠር ላይ...' : 'ትስስር ፍጠር',
                                style: GoogleFonts.notoSansEthiopic(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              style: FilledButton.styleFrom(
                                backgroundColor: accent,
                                foregroundColor: onAccent,
                                padding:
                                    const EdgeInsets.symmetric(vertical: 14),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<LinkUser?> _showUserSelectionDialog(
    List<LinkUser> users,
    String title,
  ) {
    return showDialog<LinkUser>(
      context: context,
      builder: (context) => _UserSearchDialog(allUsers: users, title: title),
    );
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
      appBar: AppBar(
        backgroundColor: bg,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: textPrimary),
        title: Text(
          'የቤተሰብ ትስስር አስተዳደር',
          style: GoogleFonts.notoSerifEthiopic(
            fontWeight: FontWeight.w700,
            fontSize: 18,
            color: textPrimary,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'አድስ',
            onPressed: _fetchInitialData,
            icon: Icon(Icons.refresh_rounded, color: textPrimary),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Divider(height: 1, thickness: 1, color: border),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'manage-family-fab',
        onPressed: _showAddLinkSheet,
        backgroundColor: accent,
        foregroundColor: onAccent,
        icon: const Icon(Icons.add_link_rounded),
        label: Text(
          'አዲስ ትስስር',
          style: GoogleFonts.notoSansEthiopic(fontWeight: FontWeight.w700),
        ),
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator(color: accent))
          : RefreshIndicator(
              onRefresh: _fetchInitialData,
              color: accent,
              child: _links.isEmpty
                  ? ListView(
                      children: [
                        SizedBox(
                          height: MediaQuery.of(context).size.height * 0.65,
                          child: Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.family_restroom_rounded,
                                  size: 48,
                                  color: textSecondary,
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  'እስካሁን የተፈጠረ የቤተሰብ ትስስር የለም።',
                                  style: GoogleFonts.notoSansEthiopic(
                                    fontSize: 14,
                                    color: textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    )
                  : Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 680),
                        child: ListView.separated(
                          padding: const EdgeInsets.fromLTRB(16, 14, 16, 96),
                          itemCount: _links.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 10),
                          itemBuilder: (context, index) {
                            final link = Map<String, dynamic>.from(
                                _links[index] as Map);
                            return Container(
                              decoration: BoxDecoration(
                                color: cardBg,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(color: border),
                              ),
                              child: ListTile(
                                contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 14, vertical: 6),
                                leading: Container(
                                  width: 40,
                                  height: 40,
                                  decoration: BoxDecoration(
                                    color: accent.withValues(
                                        alpha: isDark ? 0.16 : 0.10),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Icon(
                                    Icons.family_restroom_rounded,
                                    color: accent,
                                    size: 21,
                                  ),
                                ),
                                title: Text(
                                  link['parent_name']?.toString() ?? 'ያልታወቀ',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.notoSansEthiopic(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 14.5,
                                    color: textPrimary,
                                  ),
                                ),
                                subtitle: Padding(
                                  padding: const EdgeInsets.only(top: 4),
                                  child: Row(
                                    children: [
                                      Icon(
                                        Icons.subdirectory_arrow_right_rounded,
                                        size: 16,
                                        color: textSecondary,
                                      ),
                                      const SizedBox(width: 6),
                                      Expanded(
                                        child: Text(
                                          link['student_name']?.toString() ??
                                              'ያልታወቀ',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: GoogleFonts.notoSansEthiopic(
                                            fontSize: 13,
                                            color: textSecondary,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                trailing: IconButton(
                                  tooltip: 'ትስስር አስወግድ',
                                  icon: Icon(
                                    Icons.delete_outline_rounded,
                                    color: danger,
                                  ),
                                  onPressed: () => _handleDeleteLink(link),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
            ),
    );
  }
}

class _UserSearchDialog extends StatefulWidget {
  final List<LinkUser> allUsers;
  final String title;
  const _UserSearchDialog({required this.allUsers, required this.title});

  @override
  State<_UserSearchDialog> createState() => _UserSearchDialogState();
}

class _UserSearchDialogState extends State<_UserSearchDialog> {
  late List<LinkUser> _filteredUsers;
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _filteredUsers = widget.allUsers;
    _searchController.addListener(() {
      final query = _searchController.text.toLowerCase();
      setState(() {
        _filteredUsers = widget.allUsers
            .where((user) => user.name.toLowerCase().contains(query))
            .toList();
      });
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.watch<ThemeProvider>().isDarkMode(context);
    final cardBg = isDark ? AppColors.darkSurface : AppColors.surfaceColor;
    final fieldBg = isDark ? AppColors.darkSurface2 : AppColors.backgroundColor;
    final border = isDark ? AppColors.darkBorder : AppColors.borderColor;
    final textPrimary =
        isDark ? AppColors.textDarkPrimary : AppColors.textPrimary;
    final textSecondary =
        isDark ? AppColors.textDarkSecondary : AppColors.textSecondary;

    final maxListHeight = MediaQuery.of(context).size.height * 0.42;

    return AlertDialog(
      backgroundColor: cardBg,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: border),
      ),
      title: Text(
        widget.title,
        style: GoogleFonts.notoSerifEthiopic(
          fontSize: 16.5,
          fontWeight: FontWeight.w700,
          color: textPrimary,
        ),
      ),
      content: SizedBox(
        width: double.maxFinite,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _searchController,
              autofocus: true,
              style: GoogleFonts.notoSansEthiopic(
                fontSize: 13.5,
                color: textPrimary,
              ),
              decoration: InputDecoration(
                hintText: 'በስም ይፈልጉ...',
                hintStyle: GoogleFonts.notoSansEthiopic(
                  fontSize: 13,
                  color: textSecondary,
                ),
                prefixIcon: Icon(Icons.search_rounded, color: textSecondary),
                filled: true,
                fillColor: fieldBg,
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: border),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: border),
                ),
              ),
            ),
            const SizedBox(height: 12),
            ConstrainedBox(
              constraints: BoxConstraints(maxHeight: maxListHeight),
              child: _filteredUsers.isEmpty
                  ? Padding(
                      padding: const EdgeInsets.symmetric(vertical: 24),
                      child: Text(
                        'ምንም አባል አልተገኘም።',
                        style: GoogleFonts.notoSansEthiopic(
                          fontSize: 13,
                          color: textSecondary,
                        ),
                      ),
                    )
                  : ListView.separated(
                      shrinkWrap: true,
                      itemCount: _filteredUsers.length,
                      separatorBuilder: (_, __) =>
                          Divider(height: 1, color: border),
                      itemBuilder: (context, index) {
                        final user = _filteredUsers[index];
                        return ListTile(
                          dense: true,
                          contentPadding:
                              const EdgeInsets.symmetric(horizontal: 6),
                          title: Text(
                            user.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.notoSansEthiopic(
                              fontSize: 13.5,
                              color: textPrimary,
                            ),
                          ),
                          onTap: () => Navigator.of(context).pop(user),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(
            'ተወው',
            style: GoogleFonts.notoSansEthiopic(
              fontWeight: FontWeight.w600,
              color: textSecondary,
            ),
          ),
        ),
      ],
    );
  }
}
