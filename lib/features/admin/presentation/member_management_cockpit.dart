// lib/admin/member_management_cockpit.dart

import 'package:amde_haymanot_abalat_guday/core/constants/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:amde_haymanot_abalat_guday/core/providers/theme_provider.dart';
import 'package:amde_haymanot_abalat_guday/features/admin/data/user_admin_service.dart';
import 'package:amde_haymanot_abalat_guday/features/admin/presentation/admin_edit_user.dart';
import 'package:amde_haymanot_abalat_guday/features/admin/presentation/create_member_screen.dart';
import 'package:amde_haymanot_abalat_guday/features/admin/presentation/student_list.dart';
import 'package:amde_haymanot_abalat_guday/features/admin/data/template_service.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:collection/collection.dart';

class MemberManagementCockpit extends StatefulWidget {
  const MemberManagementCockpit({super.key});

  @override
  State<MemberManagementCockpit> createState() =>
      _MemberManagementCockpitState();
}

class _MemberManagementCockpitState extends State<MemberManagementCockpit> {
  // Stats
  Map<String, dynamic>? _stats;
  List<dynamic> _users = [];
  bool _isLoading = true;
  String _searchQuery = "";
  String? _selectedRole;
  String? _selectedClass;

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  Future<void> _fetchData() async {
    setState(() => _isLoading = true);
    try {
      final statsRes = await UserAdminService.getUserStats();
      final usersRes = await UserAdminService.getDetailedUsers(
        search: _searchQuery,
        role: _selectedRole,
        spiritualClass: _selectedClass,
      );

      if (mounted) {
        setState(() {
          if (statsRes['success'] == true) _stats = statsRes['data'];
          if (usersRes['success'] == true) _users = usersRes['data'];
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error: $e")),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final primaryColor = themeProvider.getPrimaryColor(context);
    final isDark = themeProvider.isDarkMode(context);

    final accent = isDark ? AppColors.darkPrimary : AppColors.primaryColor;
    final onAccent = isDark ? AppColors.darkOnPrimary : AppColors.onPrimary;

    return Scaffold(
      backgroundColor: themeProvider.getBackgroundColor(context),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'member-cockpit-add-fab',
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const CreateMemberScreen()),
          ).then((_) => _fetchData());
        },
        backgroundColor: accent,
        foregroundColor: onAccent,
        icon: const Icon(Icons.person_add_alt_1_rounded),
        label: Text(
          'አዲስ አባል',
          style: GoogleFonts.notoSansEthiopic(fontWeight: FontWeight.w700),
        ),
      ),
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          _buildAppBar(context, primaryColor, isDark),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 10),
              child: _buildStatsHeader(primaryColor, isDark),
            ),
          ),
          SliverToBoxAdapter(
            child: _buildFilterBar(primaryColor, isDark),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            sliver: _isLoading
                ? const SliverFillRemaining(
                    child: Center(child: CircularProgressIndicator()))
                : _users.isEmpty
                    ? SliverFillRemaining(
                        child: Center(
                          child: Text(
                            'ከማጣሪያዎ ጋር የሚመሳሰል አባል አልተገኘም።',
                            style: GoogleFonts.notoSansEthiopic(
                              color: isDark
                                  ? AppColors.textDarkSecondary
                                  : AppColors.textSecondary,
                            ),
                          ),
                        ),
                      )
                    : SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (context, index) => _buildMemberCard(
                              _users[index], primaryColor, isDark),
                          childCount: _users.length,
                        ),
                      ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 100)),
        ],
      ),
    );
  }

  Widget _buildAppBar(BuildContext context, Color primaryColor, bool isDark) {
    final bg = isDark ? AppColors.darkBackground : AppColors.backgroundColor;
    final surface = isDark ? AppColors.darkSurface : AppColors.surfaceColor;
    final border = isDark ? AppColors.darkBorder : AppColors.borderColor;
    final textPrimary =
        isDark ? AppColors.textDarkPrimary : AppColors.textPrimary;

    return SliverAppBar(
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
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      pinned: true,
      backgroundColor: bg,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      title: Text(
        'የአባላት አስተዳደር',
        style: GoogleFonts.notoSerifEthiopic(
          fontWeight: FontWeight.w700,
          color: textPrimary,
          fontSize: 19,
        ),
      ),
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: 6),
          child: IconButton(
            tooltip: 'የአባላት ዝርዝር እና PDF',
            style: IconButton.styleFrom(
              backgroundColor: surface,
              side: BorderSide(color: border),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(11),
              ),
              fixedSize: const Size(38, 38),
            ),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const UserManagementScreen()),
              );
            },
            icon: Icon(Icons.picture_as_pdf_outlined,
                size: 19, color: textPrimary),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(right: 10),
          child: IconButton(
            tooltip: 'አድስ',
            style: IconButton.styleFrom(
              backgroundColor: surface,
              side: BorderSide(color: border),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(11),
              ),
              fixedSize: const Size(38, 38),
            ),
            onPressed: _fetchData,
            icon: Icon(Icons.refresh_rounded, size: 19, color: textPrimary),
          ),
        ),
      ],
    );
  }

  Widget _buildStatsHeader(Color primaryColor, bool isDark) {
    return Row(
      children: [
        _buildStatCard(
          'ጠቅላላ አባላት',
          _stats?['totalMembers']?.toString() ?? '0',
          Icons.groups_outlined,
          primaryColor,
          isDark,
        ),
        const SizedBox(width: 12),
        _buildStatCard(
          'አስተዳዳሪዎች',
          _stats?['totalAdmins']?.toString() ?? '0',
          Icons.admin_panel_settings_outlined,
          isDark ? AppColors.accentDark : AppColors.accentColor,
          isDark,
        ),
      ],
    );
  }

  Widget _buildStatCard(
      String label, String value, IconData icon, Color color, bool isDark) {
    final surface = isDark ? AppColors.darkSurface : AppColors.surfaceColor;
    final border = isDark ? AppColors.darkBorder : AppColors.borderColor;
    final textPrimary =
        isDark ? AppColors.textDarkPrimary : AppColors.textPrimary;
    final textSecondary =
        isDark ? AppColors.textDarkSecondary : AppColors.textSecondary;

    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(height: 10),
            Text(
              value,
              style: TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.w700,
                color: textPrimary,
              ),
            ),
            Text(
              label,
              style: GoogleFonts.notoSansEthiopic(
                fontSize: 12,
                color: textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterBar(Color primaryColor, bool isDark) {
    final surface = isDark ? AppColors.darkSurface : AppColors.surfaceColor;
    final border = isDark ? AppColors.darkBorder : AppColors.borderColor;
    final textSecondary =
        isDark ? AppColors.textDarkSecondary : AppColors.textSecondary;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: TextField(
        onChanged: (val) => setState(() => _searchQuery = val),
        onSubmitted: (_) => _fetchData(),
        decoration: InputDecoration(
          hintText: 'ፈልግ (ስም፣ መለያ ቁጥር፣ ስልክ...)',
          hintStyle: GoogleFonts.notoSansEthiopic(
            fontSize: 13.5,
            color: textSecondary,
          ),
          prefixIcon: Icon(Icons.search_rounded, size: 20, color: textSecondary),
          suffixIcon: IconButton(
            icon: Icon(Icons.tune_rounded, size: 20, color: primaryColor),
            onPressed: () => _showFilterOptions(primaryColor, isDark),
          ),
          filled: true,
          fillColor: surface,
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
    );
  }

  void _showFilterOptions(Color primaryColor, bool isDark) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: BoxDecoration(
          color: isDark ? Colors.grey[900] : Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
        ),
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "አጣራ",
              style: GoogleFonts.notoSansEthiopic(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            // For now simple dropdowns or chips
            const Text("ሚና (Role)"),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              children: [
                _filterChip(
                    "ሁሉም", null, _selectedRole, (val) => _selectedRole = val),
                _filterChip("አስተዳዳሪ", "admin", _selectedRole,
                    (val) => _selectedRole = val),
                _filterChip("አገልጋይ", "servant", _selectedRole,
                    (val) => _selectedRole = val),
                _filterChip("ተራ አባል", "user", _selectedRole,
                    (val) => _selectedRole = val),
              ],
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  _fetchData();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryColor,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15)),
                ),
                child:
                    const Text("ተግብር", style: TextStyle(color: Colors.white)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _filterChip(String label, String? value, String? current,
      Function(String?) onSelected) {
    final isSelected = current == value;
    return ChoiceChip(
      label: Text(label, style: GoogleFonts.notoSansEthiopic(fontSize: 12)),
      selected: isSelected,
      onSelected: (selected) {
        setState(() => onSelected(value));
      },
    );
  }

  Widget _buildMemberCard(dynamic user, Color primaryColor, bool isDark) {
    final fullName = (user['full_name']?.toString().trim() ?? '');
    final displayName = fullName.isNotEmpty ? fullName : 'ያልታወቀ';
    final initial = fullName.isNotEmpty ? fullName[0].toUpperCase() : '?';
    final photoUrl = user['profile_image_url']?.toString().trim() ?? '';
    final hasPhoto = photoUrl.isNotEmpty;
    final identifier =
        (user['member_id']?.toString().trim().isNotEmpty == true)
            ? user['member_id'].toString().trim()
            : (user['email']?.toString().trim() ?? 'መለያ የለም');

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.surfaceColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.borderColor,
        ),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        leading: Hero(
          tag: 'avatar_${user['id']}',
          child: CircleAvatar(
            radius: 24,
            backgroundColor:
                isDark ? AppColors.darkPrimarySoft : AppColors.primarySoft,
            backgroundImage:
                hasPhoto ? CachedNetworkImageProvider(photoUrl) : null,
            child: !hasPhoto
                ? Text(
                    initial,
                    style: GoogleFonts.notoSerifEthiopic(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: primaryColor,
                    ),
                  )
                : null,
          ),
        ),
        title: Text(
          displayName,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: GoogleFonts.notoSansEthiopic(
            fontWeight: FontWeight.w700,
            fontSize: 15,
            color:
                isDark ? AppColors.textDarkPrimary : AppColors.textPrimary,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Row(
              children: [
                Icon(
                  Icons.badge_outlined,
                  size: 14,
                  color: isDark
                      ? AppColors.textDarkSecondary
                      : AppColors.textSecondary,
                ),
                const SizedBox(width: 5),
                Expanded(
                  child: Text(
                    identifier,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.notoSansEthiopic(
                      fontSize: 12,
                      color: isDark
                          ? AppColors.textDarkSecondary
                          : AppColors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            _buildRoleBadge(user['role']?.toString(), isDark),
          ],
        ),
        trailing: Icon(
          Icons.chevron_right_rounded,
          color: isDark
              ? AppColors.textDarkSecondary
              : AppColors.textSecondary,
        ),
        onTap: () => _showMemberDetails(user['id'], displayName),
      ),
    );
  }

  Widget _buildRoleBadge(String? role, bool isDark) {
    final rawRoles = (role ?? 'user')
        .split(',')
        .map((r) => r.trim().toLowerCase())
        .where((r) => r.isNotEmpty)
        .toList();
    if (rawRoles.isEmpty) rawRoles.add('user');

    final seenLabels = <String>{};
    final badges = <({String label, Color color})>[];

    final danger = isDark ? AppColors.dangerDark : AppColors.dangerLight;
    final success = isDark ? AppColors.successDark : AppColors.successLight;
    final info = isDark ? AppColors.infoDark : AppColors.infoLight;
    final accent = isDark ? AppColors.accentDark : AppColors.accentColor;

    for (final r in rawRoles) {
      String label;
      Color color;
      if (r == 'system_admin') {
        label = 'ሲስተም አስተዳዳሪ';
        color = danger;
      } else if (r == 'superior_admin') {
        label = 'የበላይ አስተዳዳሪ';
        color = danger;
      } else if (r == 'attendance_admin') {
        label = 'መገኘት';
        color = accent;
      } else if (r == 'grade_admin') {
        label = 'ውጤት';
        color = accent;
      } else if (r == 'library_admin') {
        label = 'ቤተ-መጽሐፍት';
        color = accent;
      } else if (r == 'plan_admin') {
        label = 'እቅድ';
        color = accent;
      } else if (r == 'development_admin') {
        label = 'እድገት';
        color = accent;
      } else if (r.contains('admin')) {
        label = 'አስተዳዳሪ';
        color = danger;
      } else if (r.contains('servant')) {
        label = 'አገልጋይ';
        color = success;
      } else {
        label = 'አባል';
        color = info;
      }

      if (seenLabels.add(label)) {
        badges.add((label: label, color: color));
      }
    }

    return Wrap(
      spacing: 4,
      runSpacing: 4,
      children: badges.map((b) {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
          decoration: BoxDecoration(
            color: b.color.withValues(alpha: isDark ? 0.16 : 0.10),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: b.color.withValues(alpha: 0.3)),
          ),
          child: Text(
            b.label,
            style: GoogleFonts.notoSansEthiopic(
              fontSize: 10,
              color: b.color,
              fontWeight: FontWeight.w700,
            ),
          ),
        );
      }).toList(),
    );
  }

  void _showMemberDetails(String userId, String name) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => MemberDetailSheet(userId: userId, name: name),
    ).then((_) => _fetchData());
  }
}

class MemberDetailSheet extends StatefulWidget {
  final String userId;
  final String name;

  const MemberDetailSheet(
      {super.key, required this.userId, required this.name});

  @override
  State<MemberDetailSheet> createState() => _MemberDetailSheetState();
}

class _MemberDetailSheetState extends State<MemberDetailSheet> {
  Map<String, dynamic>? _userDetail;
  List<dynamic> _customFields = [];
  Map<String, dynamic> _selectedCustomFieldValues = {};
  bool _isLoading = true;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _loadUserDetail();
  }

  Future<void> _loadUserDetail() async {
    setState(() => _isLoading = true);
    try {
      final results = await Future.wait([
        UserAdminService.getFullUserDetail(widget.userId),
        TemplateService.getCustomFields(),
      ]);

      final userRes = results[0];
      final fieldsRes = results[1];

      if (mounted) {
        setState(() {
          if (userRes['success'] == true) {
            _userDetail = userRes['data'];
            // Extract custom field values
            final rawCustomValues = _userDetail?['custom_field_values'];
            _selectedCustomFieldValues = {};
            if (rawCustomValues is List) {
              for (var item in rawCustomValues) {
                if (item['field_id'] == null) continue;
                final fid = item['field_id'].toString();
                final val =
                    (item['value'] ?? item['option_id'] ?? item['value_text'])
                        ?.toString();
                if (val == null) continue;

                if (_selectedCustomFieldValues.containsKey(fid)) {
                  final existing = _selectedCustomFieldValues[fid];
                  if (existing is List) {
                    if (!existing.contains(val)) existing.add(val);
                  } else if (existing != val) {
                    _selectedCustomFieldValues[fid] = [existing, val];
                  }
                } else {
                  _selectedCustomFieldValues[fid] = val;
                }
              }
            } else if (rawCustomValues is Map) {
              _selectedCustomFieldValues =
                  Map<String, dynamic>.from(rawCustomValues);
            }
          }
          if (fieldsRes['success'] == true) {
            _customFields = fieldsRes['data'];
          }
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _updateAdminField(Map<String, dynamic> updates) async {
    setState(() => _isSaving = true);
    try {
      final res = await UserAdminService.updateUserByAdmin(
        userId: widget.userId,
        updates: updates,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(res['success'] == true ? "ተሳክቷል!" : "ስህተት ተከስቷል!"),
            backgroundColor: res['success'] == true ? Colors.green : Colors.red,
          ),
        );
        if (res['success'] == true) {
          _loadUserDetail();
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text("Error: $e")));
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDark = themeProvider.isDarkMode(context);
    final primaryColor = themeProvider.getPrimaryColor(context);

    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF121212) : Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
      ),
      child: Stack(
        children: [
          if (_isLoading)
            const Center(child: CircularProgressIndicator())
          else if (_userDetail == null)
            const Center(child: Text("መረጃ ማግኘት አልተቻለም"))
          else
            SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 5,
                      decoration: BoxDecoration(
                        color: Colors.grey[600],
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  _buildHeader(isDark, primaryColor),
                  const SizedBox(height: 30),
                  _buildSectionTitle("የአስተዳደር መረጃ (ኤዲት ይቻላል)",
                      Icons.settings_outlined, primaryColor),
                  const SizedBox(height: 15),
                  _buildAdminControls(primaryColor, isDark),
                  const SizedBox(height: 30),
                  _buildSectionTitle(
                      "የአባል መረጃ (ለማየት ብቻ)", Icons.person_outline_rounded, primaryColor),
                  const SizedBox(height: 15),
                  _buildReadOnlyInfo(isDark),
                ],
              ),
            ),
          if (_isSaving)
            Container(
              color: Colors.black26,
              child: const Center(child: CircularProgressIndicator()),
            ),
        ],
      ),
    );
  }

  Widget _buildHeader(bool isDark, Color primaryColor) {
    return Row(
      children: [
        CircleAvatar(
          radius: 35,
          backgroundImage: _userDetail!['profile_image_url'] != null
              ? CachedNetworkImageProvider(_userDetail!['profile_image_url'])
              : null,
          child: _userDetail!['profile_image_url'] == null
              ? Text(_userDetail!['full_name']?[0] ?? "?",
                  style: const TextStyle(fontSize: 24))
              : null,
        ),
        const SizedBox(width: 20),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _userDetail!['full_name'] ?? "Unknown",
                style: GoogleFonts.notoSansEthiopic(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : Colors.black87,
                ),
              ),
              Text(
                (_userDetail!['member_id']?.toString().isNotEmpty == true)
                    ? _userDetail!['member_id'].toString()
                    : (_userDetail!['email'] ?? 'No ID'),
                style: TextStyle(
                  color: Colors.grey[600],
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  OutlinedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => AdminEditUserScreen(
                            userId: widget.userId,
                            userName: _userDetail!['full_name'] ?? widget.name,
                          ),
                        ),
                      ).then((didUpdate) {
                        if (didUpdate == true) {
                          _loadUserDetail();
                        }
                      });
                    },
                    icon: const Icon(Icons.edit_outlined, size: 16),
                    label: Text(
                      'ሙሉ መረጃ ቀይር',
                      style: GoogleFonts.notoSansEthiopic(fontSize: 12),
                    ),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 4),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                  OutlinedButton.icon(
                    onPressed: _handleAdminResetPassword,
                    icon: const Icon(Icons.vpn_key_outlined, size: 16),
                    label: Text(
                      'የይለፍ ቃል ዳግም አስጀምር',
                      style: GoogleFonts.notoSansEthiopic(fontSize: 12),
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.orange[800],
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 4),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _handleAdminResetPassword() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          'የይለፍ ቃል ዳግም አስጀምር',
          style: GoogleFonts.notoSansEthiopic(fontWeight: FontWeight.bold),
        ),
        content: Text(
          'ለ${_userDetail?['full_name'] ?? widget.name} አዲስ ጊዜያዊ የይለፍ ቃል ይፈጠር?',
          style: GoogleFonts.notoSansEthiopic(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('ሰርዝ'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('አዎ፣ ቀይር'),
          ),
        ],
      ),
    );
    if (confirm != true || !mounted) return;

    final res = await UserAdminService.resetUserPassword(widget.userId);
    if (!mounted) return;

    if (res['success'] == true && res['data'] != null) {
      final data = res['data'] as Map<String, dynamic>;
      final memberId = data['member_id']?.toString() ??
          _userDetail?['member_id']?.toString() ??
          '';
      final tempPass = data['temporary_password']?.toString() ?? '';
      final slip = 'Member ID: $memberId\nNew Password: $tempPass';

      await showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(
            'አዲስ የይለፍ ቃል ተፈጥሯል',
            style: GoogleFonts.notoSansEthiopic(fontWeight: FontWeight.bold),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (memberId.isNotEmpty) SelectableText('Member ID: $memberId'),
              const SizedBox(height: 8),
              SelectableText(
                'Password: $tempPass',
                style:
                    const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          actions: [
            TextButton.icon(
              onPressed: () {
                Clipboard.setData(ClipboardData(text: slip));
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Copied to clipboard!')),
                );
              },
              icon: const Icon(Icons.copy, size: 18),
              label: const Text('Copy'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('እሺ'),
            ),
          ],
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(res['message']?.toString() ?? 'Reset failed'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Widget _buildSectionTitle(String title, IconData icon, Color primaryColor) {
    return Row(
      children: [
        Icon(icon, color: primaryColor, size: 20),
        const SizedBox(width: 8),
        Text(
          title,
          style: GoogleFonts.notoSansEthiopic(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: primaryColor,
          ),
        ),
      ],
    );
  }

  Widget _buildAdminControls(Color primaryColor, bool isDark) {
    return Column(
      children: [
        _buildAdminTile(
          "የአገልግሎት ሁኔታ",
          _userDetail!['service_status'] ?? "Inactive",
          Icons.insights_rounded,
          onTap: () => _updateAdminField({
            'service_status': _userDetail!['service_status'] == 'Active'
                ? 'Inactive'
                : 'Active'
          }),
          trailing: Switch(
            value: _userDetail!['service_status'] == 'Active',
            onChanged: (val) => _updateAdminField(
                {'service_status': val ? 'Active' : 'Inactive'}),
            activeTrackColor: primaryColor.withValues(alpha: 0.5),
            activeThumbColor: primaryColor,
          ),
        ),
        _buildAdminTile(
          "መታወቂያ",
          (_userDetail!['is_verified'] == 1 ||
                  _userDetail!['is_verified'] == true)
              ? "የጸደቀ"
              : "ያልጸደቀ",
          Icons.verified_outlined,
          onTap: (_userDetail!['is_verified'] == 1 ||
                  _userDetail!['is_verified'] == true ||
                  _isSaving)
              ? null
              : () => _verifyUser(),
          trailing: Icon(
            (_userDetail!['is_verified'] == 1 ||
                    _userDetail!['is_verified'] == true)
                ? Icons.verified_rounded
                : Icons.verified_outlined,
            color: (_userDetail!['is_verified'] == 1 ||
                    _userDetail!['is_verified'] == true)
                ? Colors.green
                : Colors.grey,
          ),
        ),
        _buildAdminTile(
          "ሚና (Role)",
          _userDetail!['role'] ?? "user",
          Icons.shield_outlined,
          onTap: _isSaving ? null : () => _showRolePicker(primaryColor, isDark),
          trailing: const Icon(Icons.edit_outlined),
        ),
      ],
    );
  }

  Future<void> _verifyUser() async {
    setState(() => _isSaving = true);
    final messenger = ScaffoldMessenger.of(context);
    try {
      final res = await UserAdminService.verifyUser(widget.userId);
      if (mounted) {
        final wasSuccessful = res['success'] == true;
        messenger.showSnackBar(
          SnackBar(
            content:
                Text(wasSuccessful ? "ተጠቃሚው በተሳካ ሁኔታ ጸድቋል!" : "ለማጽደቅ አልተቻለም!"),
            backgroundColor: wasSuccessful ? Colors.green : Colors.red,
          ),
        );
        if (wasSuccessful) {
          _loadUserDetail();
        }
      }
    } catch (e) {
      debugPrint("Verification error: $e");
      if (mounted) {
        messenger.showSnackBar(SnackBar(content: Text("Error: $e")));
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  Widget _buildAdminTile(String label, String value, IconData icon,
      {VoidCallback? onTap, Widget? trailing}) {
    return ListTile(
      onTap: onTap,
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, size: 22),
      title: Text(label, style: GoogleFonts.notoSansEthiopic(fontSize: 14)),
      subtitle:
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
      trailing: trailing,
    );
  }

  Widget _buildReadOnlyInfo(bool isDark) {
    if (_userDetail == null) return const SizedBox.shrink();

    return Column(
      children: [
        _buildInfoCategory("ጠቅላላ", [
          _infoRow("ስልክ", _userDetail!['phone_number']),
          _infoRow("የትውልድ ቀን", _userDetail!['dob']),
          ..._getTabCustomFields('PERSONAL'),
        ]),
        _buildInfoCategory("መንፈሳዊ", [
          _infoRow("ክርስቲያናዊ ስም", _userDetail!['christian_name']),
          _infoRow("የንስሐ አባት", _userDetail!['confession_father_name']),
          _infoRow("የመንፈሳዊ ክፍል", _userDetail!['spiritual_class']),
          ..._getTabCustomFields('SPIRITUAL'),
        ]),
        _buildInfoCategory("ትምህርት", [
          _infoRow("የትምህርት ደረጃ", _userDetail!['academic_level']),
          _infoRow("ክፍል", _userDetail!['kifil']),
          ..._getTabCustomFields('EDUCATION'),
        ]),
        _buildInfoCategory("ቤተሰብ", [
          _infoRow("የእናት ስም", _userDetail!['mother_name']),
          _infoRow("የአሳዳጊ ስም", _userDetail!['parent_name']),
          _infoRow("የአሳዳጊ ስልክ", _userDetail!['parent_phone_number']),
          ..._getTabCustomFields('FAMILY'),
        ]),
      ],
    );
  }

  Widget _buildInfoCategory(String title, List<Widget> children) {
    if (children.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 4,
                height: 14,
                decoration: BoxDecoration(
                  color: Colors.grey[400],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    );
  }

  List<Widget> _getTabCustomFields(String tabName) {
    final fields = _customFields
        .where((field) =>
            field['profile_tab']?.toString().toUpperCase() == tabName)
        .toList();

    return fields.map((field) {
      final fieldId = field['id'].toString();
      final rawValue = _selectedCustomFieldValues[fieldId];
      if (rawValue == null) return const SizedBox.shrink();

      final options = field['options'] as List<dynamic>? ?? [];
      final fieldType =
          (field['field_type'] ?? field['type'])?.toString().toUpperCase() ??
              'TEXT';

      String displayValue = "";

      if (rawValue is List) {
        final optionNames = <String>[];
        for (var vid in rawValue) {
          final opt = options
              .firstWhereOrNull((o) => o['id'].toString() == vid.toString());
          if (opt != null) optionNames.add(opt['option_value'] ?? "");
        }
        displayValue =
            optionNames.isNotEmpty ? optionNames.join(", ") : "ያልተጠቀሰ";
      } else if (options.isNotEmpty &&
          ['DROPDOWN', 'RADIO', 'VOTE'].contains(fieldType)) {
        final opt = options
            .firstWhereOrNull((o) => o['id'].toString() == rawValue.toString());
        displayValue = opt?['option_value'] ?? rawValue.toString();
      } else if (fieldType == 'TOGGLE' ||
          fieldType == 'BOOLEAN' ||
          fieldType == 'YES/NO TOGGLE') {
        displayValue = (rawValue == 'true' || rawValue == '1') ? "አዎ" : "አይ";
      } else {
        displayValue = rawValue.toString();
      }

      return _infoRow(field['name'] ?? "Unknown", displayValue);
    }).toList();
  }

  Widget _infoRow(String label, String? value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Flexible(
            flex: 2,
            child: Text(
              label,
              style: GoogleFonts.notoSansEthiopic(
                color: Colors.grey[600],
                fontSize: 13,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 3,
            child: Text(
              (value != null && value.trim().isNotEmpty) ? value : "ያልተጠቀሰ",
              textAlign: TextAlign.end,
              style: GoogleFonts.notoSansEthiopic(
                fontWeight: FontWeight.w500,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showRolePicker(Color primaryColor, bool isDark) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("ሚና ይምረጡ"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
                title: const Text("አስተዳዳሪ"),
                onTap: () {
                  Navigator.pop(context);
                  _updateRole("admin", true);
                }),
            ListTile(
                title: const Text("አገልጋይ"),
                onTap: () {
                  Navigator.pop(context);
                  _updateRole("servant", true);
                }),
            ListTile(
                title: const Text("ተራ አባል"),
                onTap: () {
                  Navigator.pop(context);
                  _updateRole("user", false);
                }),
          ],
        ),
      ),
    );
  }

  Future<void> _updateRole(String role, bool isAdmin) async {
    setState(() => _isSaving = true);
    try {
      await UserAdminService.updateUserRoles(
        userId: widget.userId,
        shouldBeAdmin: isAdmin,
        role: role,
      );
      _loadUserDetail();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text("Error: $e")));
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }
}
