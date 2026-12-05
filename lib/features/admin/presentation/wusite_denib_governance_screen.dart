import 'package:amde_haymanot_abalat_guday/core/constants/app_colors.dart';
import 'package:amde_haymanot_abalat_guday/core/providers/theme_provider.dart';
import 'package:amde_haymanot_abalat_guday/features/admin/data/governance_service.dart';
import 'package:amde_haymanot_abalat_guday/features/admin/data/user_admin_service.dart';
import 'package:amde_haymanot_abalat_guday/shared/widgets/admin_ux_helpers.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

/// Wusite Denib Custom Structure & 2-Level Delegated Promotion Screen:
/// - Level 1: ሰብሳቢ promotes only top-level ሥራ አስፈጻሚ (Main Department Heads, ም/ሰብሳቢ, ዋና ጸሐፊ)
/// - Level 2: Each Main Dept Head promotes only their own ፀሐፊ, ንዑሳን ክፍላት & አስጠኚ (with stage group)
/// - ቁጥጥር ክፍል initiates >50% majority-vote requests for promoting/revoking ሰብሳቢ.
class WusiteDenibGovernanceScreen extends StatefulWidget {
  const WusiteDenibGovernanceScreen({super.key});

  @override
  State<WusiteDenibGovernanceScreen> createState() =>
      _WusiteDenibGovernanceScreenState();
}

class _WusiteDenibGovernanceScreenState
    extends State<WusiteDenibGovernanceScreen> {
  bool _isLoading = true;
  List<Map<String, dynamic>> _departments = [];
  List<Map<String, dynamic>> _assignments = [];
  List<Map<String, dynamic>> _stageGroups = [];
  Map<String, dynamic> _myContext = {};

  @override
  void initState() {
    super.initState();
    _loadStructure();
  }

  Future<void> _loadStructure() async {
    setState(() => _isLoading = true);
    final res = await GovernanceService.getStructure();
    if (!mounted) return;
    if (res['success'] == true && res['data'] is Map) {
      final data = res['data'] as Map<String, dynamic>;
      setState(() {
        _departments = List<Map<String, dynamic>>.from(
          (data['departments'] as List? ?? [])
              .map((e) => Map<String, dynamic>.from(e)),
        );
        _assignments = List<Map<String, dynamic>>.from(
          (data['assignments'] as List? ?? [])
              .map((e) => Map<String, dynamic>.from(e)),
        );
        _stageGroups = List<Map<String, dynamic>>.from(
          (data['stage_groups'] as List? ?? [])
              .map((e) => Map<String, dynamic>.from(e)),
        );
        _myContext = Map<String, dynamic>.from(data['my_context'] ?? {});
        _isLoading = false;
      });
    } else {
      setState(() => _isLoading = false);
      AdminUxHelpers.showFeedback(
        context,
        message: res['message']?.toString() ?? 'መዋቅሩን መጫን አልተሳካም።',
        isError: true,
      );
    }
  }

  String _roleLabel(String? role) {
    switch (role) {
      case 'kutitir_head':
        return 'የቁጥጥር ክፍል ሰብሳቢ';
      case 'kutitir_member':
        return 'የቁጥጥር ክፍል አባል';
      case 'sebsabi':
        return 'ሰብሳቢ';
      case 'mikitil_sebsabi':
        return 'ም/ሰብሳቢ';
      case 'wana_tsehafi':
        return 'ዋና ጸሐፊ';
      case 'dept_head':
        return 'የክፍሉ ሰብሳቢ';
      case 'dept_secretary':
        return 'የክፍሉ ፀሐፊ';
      case 'sub_dept_lead':
        return 'የንዑስ ክፍል ተጠሪ';
      case 'astegni':
        return 'አስጠኚ';
      default:
        return role ?? '';
    }
  }

  Future<void> _showPromoteSheet({Map<String, dynamic>? scopedDept}) async {
    List<dynamic> users = [];
    try {
      users = await UserAdminService.getAllUsers();
    } catch (_) {}
    if (!mounted) return;

    final isDeptScoped = scopedDept != null;
    String? selectedUserId;
    String selectedRole = isDeptScoped ? 'dept_secretary' : 'dept_head';
    int? selectedDeptId = isDeptScoped ? scopedDept['id'] as int : null;
    int? selectedSubDeptId;
    String? selectedStageGroup;

    final subDepts = isDeptScoped
        ? List<Map<String, dynamic>>.from(
            (scopedDept['sub_departments'] as List? ?? [])
                .map((e) => Map<String, dynamic>.from(e)),
          )
        : <Map<String, dynamic>>[];

    final roleOptions = isDeptScoped
        ? [
            (code: 'dept_secretary', label: 'የክፍሉ ፀሐፊ'),
            (code: 'sub_dept_lead', label: 'የንዑስ ክፍል ተጠሪ'),
            if (scopedDept['code'] == 'mezmur')
              (code: 'astegni', label: 'አስጠኚ (በምድብ)'),
          ]
        : [
            (code: 'dept_head', label: 'የዋና ክፍል ሰብሳቢ (ሥራ አስፈጻሚ)'),
            (code: 'mikitil_sebsabi', label: 'ም/ሰብሳቢ'),
            (code: 'wana_tsehafi', label: 'ዋና ጸሐፊ'),
          ];

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => SafeArea(
          child: Padding(
            padding: EdgeInsets.only(
              left: 20,
              right: 20,
              top: 16,
              bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    isDeptScoped
                        ? '${scopedDept['name_am']} — ፀሐፊ / ንዑስ ክፍል ምደባ'
                        : 'የሥራ አስፈጻሚ (ዋና ክፍል ሰብሳቢ) ምደባ',
                    style: GoogleFonts.notoSerifEthiopic(
                      fontSize: 16.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 14),
                  DropdownButtonFormField<String>(
                    initialValue: selectedUserId,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'አባል ይምረጡ',
                      border: OutlineInputBorder(),
                    ),
                    items: users
                        .map(
                          (u) => DropdownMenuItem<String>(
                            value: u['id'].toString(),
                            child: Text(
                              '${u['full_name'] ?? 'ያልታወቀ'} (${u['member_id'] ?? ''})',
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (v) => setModalState(() => selectedUserId = v),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: selectedRole,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'የኃላፊነት ደረጃ',
                      border: OutlineInputBorder(),
                    ),
                    items: roleOptions
                        .map(
                          (r) => DropdownMenuItem<String>(
                            value: r.code,
                            child: Text(r.label, overflow: TextOverflow.ellipsis),
                          ),
                        )
                        .toList(),
                    onChanged: (v) =>
                        setModalState(() => selectedRole = v ?? selectedRole),
                  ),
                  if (!isDeptScoped && selectedRole == 'dept_head') ...[
                    const SizedBox(height: 12),
                    DropdownButtonFormField<int>(
                      initialValue: selectedDeptId,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'ዋና የአገልግሎት ክፍል ይምረጡ',
                        border: OutlineInputBorder(),
                      ),
                      items: _departments
                          .where((d) => d['code'] != 'kutitir')
                          .map(
                            (d) => DropdownMenuItem<int>(
                              value: d['id'] as int,
                              child: Text(
                                d['name_am']?.toString() ?? '',
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: (v) => setModalState(() => selectedDeptId = v),
                    ),
                  ],
                  if (isDeptScoped &&
                      selectedRole == 'sub_dept_lead' &&
                      subDepts.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    DropdownButtonFormField<int>(
                      initialValue: selectedSubDeptId,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'ንዑስ ክፍል ይምረጡ',
                        border: OutlineInputBorder(),
                      ),
                      items: subDepts
                          .map(
                            (sd) => DropdownMenuItem<int>(
                              value: sd['id'] as int,
                              child: Text(
                                sd['name_am']?.toString() ?? '',
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: (v) =>
                          setModalState(() => selectedSubDeptId = v),
                    ),
                  ],
                  if (selectedRole == 'astegni') ...[
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      initialValue: selectedStageGroup,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'የሚያገለግሉበት ምድብ (ደቂቃን / ሕፃናት / ታዳጊ...)',
                        border: OutlineInputBorder(),
                      ),
                      items: _stageGroups
                          .map(
                            (sg) => DropdownMenuItem<String>(
                              value: sg['name_am']?.toString(),
                              child: Text(
                                sg['name_am']?.toString() ?? '',
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: (v) =>
                          setModalState(() => selectedStageGroup = v),
                    ),
                  ],
                  const SizedBox(height: 18),
                  FilledButton.icon(
                    onPressed: selectedUserId == null
                        ? null
                        : () async {
                            final res = await GovernanceService.promoteMember(
                              userId: selectedUserId!,
                              officeRole: selectedRole,
                              departmentId: selectedDeptId,
                              subDepartmentId: selectedSubDeptId,
                              assignedStageGroup: selectedStageGroup,
                            );
                            if (!mounted) return;
                            if (ctx.mounted) Navigator.pop(ctx);
                            final ok = res['success'] == true;
                            AdminUxHelpers.showFeedback(
                              context,
                              message: res['message']?.toString() ?? 'ተጠናቋል።',
                              isError: !ok,
                            );
                            if (ok) _loadStructure();
                          },
                    icon: const Icon(Icons.verified_user_rounded, size: 18),
                    label: Text(
                      'ኃላፊነት ስጥ',
                      style: GoogleFonts.notoSansEthiopic(
                          fontWeight: FontWeight.w700),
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

  Future<void> _showAddDeptDialog() async {
    final nameCtrl = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('አዲስ ብጁ ክፍል ፍጠር',
            style: GoogleFonts.notoSerifEthiopic(fontWeight: FontWeight.w700)),
        content: TextField(
          controller: nameCtrl,
          decoration: const InputDecoration(
            labelText: 'የክፍሉ ስም (በአማርኛ)',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('ተወው')),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('ፍጠር')),
        ],
      ),
    );
    if (ok != true || nameCtrl.text.trim().isEmpty) return;
    final res = await GovernanceService.createDepartment(
      nameAm: nameCtrl.text.trim(),
    );
    if (!mounted) return;
    final success = res['success'] == true;
    AdminUxHelpers.showFeedback(
      context,
      message: res['message']?.toString() ?? 'ተፈጥሯል።',
      isError: !success,
    );
    if (success) _loadStructure();
  }

  Future<void> _revokeAssignment(Map<String, dynamic> a) async {
    final confirmed = await AdminUxHelpers.confirmDelete(
      context,
      title: 'ኃላፊነት ይነሳ?',
      message:
          'የ "${a['full_name'] ?? 'አባል'}" (${_roleLabel(a['office_role'])}) ኃላፊነት እንዲነሳ ይፈልጋሉ?',
      confirmLabel: 'አንሳ',
      icon: Icons.person_remove_outlined,
    );
    if (!confirmed || !mounted) return;

    final res = await GovernanceService.revokeAssignment(a['id'] as int);
    if (!mounted) return;
    final ok = res['success'] == true;
    AdminUxHelpers.showFeedback(
      context,
      message: res['message']?.toString() ?? 'ተነስቷል።',
      isError: !ok,
    );
    if (ok) _loadStructure();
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

    final isEffectiveSebsabi = _myContext['isEffectiveSebsabi'] == true ||
        _myContext['isSystemAdmin'] == true;
    final headDeptIds = List<int>.from(
      (_myContext['headDeptIds'] as List? ?? [])
          .map((e) => int.tryParse(e.toString()) ?? -1),
    );

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: bg,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: textPrimary),
        title: Text(
          'የውስጠ ደንብ መዋቅር እና ሹመት',
          style: GoogleFonts.notoSerifEthiopic(
            fontWeight: FontWeight.w700,
            fontSize: 17.5,
            color: textPrimary,
          ),
        ),
        actions: [
          if (isEffectiveSebsabi)
            IconButton(
              tooltip: 'አዲስ ብጁ ክፍል ፍጠር',
              onPressed: _showAddDeptDialog,
              icon: Icon(Icons.add_business_rounded, color: accent),
            ),
          IconButton(
            tooltip: 'አድስ',
            onPressed: _loadStructure,
            icon: Icon(Icons.refresh_rounded, color: textPrimary),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Divider(height: 1, thickness: 1, color: border),
        ),
      ),
      floatingActionButton: isEffectiveSebsabi
          ? FloatingActionButton.extended(
              heroTag: 'wusite-denib-promote-fab',
              onPressed: () => _showPromoteSheet(),
              backgroundColor: accent,
              foregroundColor: onAccent,
              icon: const Icon(Icons.admin_panel_settings_rounded),
              label: Text(
                'ሥራ አስፈጻሚ ሹም',
                style: GoogleFonts.notoSansEthiopic(fontWeight: FontWeight.w700),
              ),
            )
          : null,
      body: _isLoading
          ? Center(child: CircularProgressIndicator(color: accent))
          : RefreshIndicator(
              onRefresh: _loadStructure,
              color: accent,
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 700),
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 96),
                    children: [
                      if (_departments.isEmpty)
                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: cardBg,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: border),
                          ),
                          child: Column(
                            children: [
                              Text(
                                'የሰንበት ት/ቤቱ 11 ክፍሎች ገና አልተዘጋጁም።',
                                style: GoogleFonts.notoSansEthiopic(
                                  fontWeight: FontWeight.w600,
                                  color: textPrimary,
                                ),
                              ),
                              const SizedBox(height: 12),
                              FilledButton.icon(
                                onPressed: () async {
                                  final res = await GovernanceService
                                      .applyWusiteDenibPreset();
                                  if (!mounted) return;
                                  AdminUxHelpers.showFeedback(
                                    context,
                                    message: res['message']?.toString() ?? '',
                                    isError: res['success'] != true,
                                  );
                                  _loadStructure();
                                },
                                icon: const Icon(Icons.auto_awesome_rounded),
                                label: Text(
                                  'የዓምደ ሃይማኖት 11 ክፍሎች አዘጋጅ',
                                  style: GoogleFonts.notoSansEthiopic(
                                      fontWeight: FontWeight.w700),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ..._departments.map((dept) {
                        final deptId = dept['id'] as int;
                        final deptAssignments = _assignments
                            .where((a) => a['department_id'] == deptId)
                            .toList();
                        final subDepts = List<Map<String, dynamic>>.from(
                          (dept['sub_departments'] as List? ?? [])
                              .map((e) => Map<String, dynamic>.from(e)),
                        );
                        final isOversight = dept['is_oversight'] == 1;

                        return Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          decoration: BoxDecoration(
                            color: cardBg,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: isOversight
                                  ? accent.withValues(alpha: 0.5)
                                  : border,
                            ),
                          ),
                          child: Theme(
                            data: Theme.of(context)
                                .copyWith(dividerColor: Colors.transparent),
                            child: ExpansionTile(
                              leading: Icon(
                                isOversight
                                    ? Icons.shield_outlined
                                    : Icons.account_tree_outlined,
                                color: accent,
                              ),
                              title: Text(
                                dept['name_am']?.toString() ?? '',
                                style: GoogleFonts.notoSerifEthiopic(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 15,
                                  color: textPrimary,
                                ),
                              ),
                              subtitle: Text(
                                '${dept['article_ref'] ?? ''} • ${subDepts.length} ንዑሳን • ${deptAssignments.length} ኃላፊዎች',
                                style: GoogleFonts.notoSansEthiopic(
                                  fontSize: 12,
                                  color: textSecondary,
                                ),
                              ),
                              children: [
                                Divider(height: 1, color: border),
                                Padding(
                                  padding:
                                      const EdgeInsets.fromLTRB(14, 10, 14, 14),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      if (deptAssignments.isEmpty)
                                        Text(
                                          'እስካሁን የተመደበ ኃላፊ የለም።',
                                          style: GoogleFonts.notoSansEthiopic(
                                            fontSize: 12.5,
                                            color: textSecondary,
                                          ),
                                        )
                                      else
                                        ...deptAssignments.map(
                                          (a) => ListTile(
                                            dense: true,
                                            contentPadding: EdgeInsets.zero,
                                            title: Text(
                                              a['full_name']?.toString() ??
                                                  'ያልታወቀ',
                                              style:
                                                  GoogleFonts.notoSansEthiopic(
                                                fontWeight: FontWeight.w600,
                                                color: textPrimary,
                                              ),
                                            ),
                                            subtitle: Text(
                                              '${_roleLabel(a['office_role'])}${a['sub_dept_name_am'] != null ? ' — ${a['sub_dept_name_am']}' : ''}${a['assigned_stage_group'] != null ? ' (${a['assigned_stage_group']})' : ''}',
                                              style:
                                                  GoogleFonts.notoSansEthiopic(
                                                fontSize: 12,
                                                color: textSecondary,
                                              ),
                                            ),
                                            trailing: IconButton(
                                              tooltip: 'ኃላፊነት አንሳ',
                                              icon: Icon(
                                                Icons.person_remove_outlined,
                                                size: 19,
                                                color: danger,
                                              ),
                                              onPressed: () =>
                                                  _revokeAssignment(a),
                                            ),
                                          ),
                                        ),
                                      if (headDeptIds.contains(deptId)) ...[
                                        const SizedBox(height: 8),
                                        OutlinedButton.icon(
                                          onPressed: () =>
                                              _showPromoteSheet(scopedDept: dept),
                                          icon: const Icon(
                                              Icons.person_add_outlined,
                                              size: 17),
                                          label: Text(
                                            'ፀሐፊ / ንዑስ ክፍል ተጠሪ ሹም',
                                            style: GoogleFonts.notoSansEthiopic(
                                              fontSize: 12.5,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }),
                    ],
                  ),
                ),
              ),
            ),
    );
  }
}
