import 'package:amde_haymanot_abalat_guday/core/constants/app_colors.dart';
import 'package:amde_haymanot_abalat_guday/core/providers/tenant_provider.dart';
import 'package:amde_haymanot_abalat_guday/core/providers/theme_provider.dart';
import 'package:amde_haymanot_abalat_guday/core/providers/user_provider.dart';
import 'package:amde_haymanot_abalat_guday/features/activities/presentation/activity_screen.dart';
import 'package:amde_haymanot_abalat_guday/features/activities/presentation/private_space_screen.dart';
import 'package:amde_haymanot_abalat_guday/features/admin/presentation/approval_inbox_screen.dart';
import 'package:amde_haymanot_abalat_guday/features/admin/presentation/content_management_hub_screen.dart';
import 'package:amde_haymanot_abalat_guday/features/admin/presentation/member_management_cockpit.dart';
import 'package:amde_haymanot_abalat_guday/features/admin/presentation/permission_management.dart';
import 'package:amde_haymanot_abalat_guday/features/admin/presentation/profile_setup_hub_screen.dart';
import 'package:amde_haymanot_abalat_guday/features/admin/presentation/profile_template_builder.dart';
import 'package:amde_haymanot_abalat_guday/features/admin/presentation/school_audit_hub_screen.dart';
import 'package:amde_haymanot_abalat_guday/features/admin/presentation/student_list.dart';
import 'package:amde_haymanot_abalat_guday/features/admin/presentation/trash_screen.dart';
import 'package:amde_haymanot_abalat_guday/features/admin/presentation/wusite_denib_governance_screen.dart';
import 'package:amde_haymanot_abalat_guday/features/notifications/presentation/notifications_screen.dart';
import 'package:amde_haymanot_abalat_guday/features/attendance/presentation/attendance_manager.dart';
import 'package:amde_haymanot_abalat_guday/features/attendance/presentation/attendance_summary_screen.dart';
import 'package:amde_haymanot_abalat_guday/features/family/presentation/family_view_screen.dart';
import 'package:amde_haymanot_abalat_guday/features/family/presentation/manage_family_screen.dart';
import 'package:amde_haymanot_abalat_guday/features/grades/presentation/grade_management_screen.dart';
import 'package:amde_haymanot_abalat_guday/features/library/presentation/library_director_screen.dart';
import 'package:amde_haymanot_abalat_guday/features/plans/presentation/plan_management_screen.dart';
import 'package:amde_haymanot_abalat_guday/features/profile/presentation/about_us_screen.dart';
import 'package:amde_haymanot_abalat_guday/features/profile/presentation/amde_platform_screen.dart';
import 'package:amde_haymanot_abalat_guday/features/profile/presentation/user_attendance_history.dart';
import 'package:amde_haymanot_abalat_guday/features/system_admin/presentation/platform_analytics_screen.dart';
import 'package:amde_haymanot_abalat_guday/features/system_admin/presentation/schools_list_screen.dart';
import 'package:amde_haymanot_abalat_guday/features/system_admin/presentation/system_admin_dashboard.dart';
import 'package:amde_haymanot_abalat_guday/features/system_admin/presentation/system_audit_logs_screen.dart';
import 'package:amde_haymanot_abalat_guday/features/system_admin/presentation/system_settings_screen.dart';
import 'package:amde_haymanot_abalat_guday/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

class AppDrawer extends StatelessWidget {
  final int selectedIndex;
  final Function(int) onItemTapped;

  const AppDrawer({
    super.key,
    required this.selectedIndex,
    required this.onItemTapped,
  });

  void _pushScreen(BuildContext context, Widget screen) {
    Navigator.pop(context);
    Navigator.push(context, MaterialPageRoute(builder: (context) => screen));
  }

  void _handleNavigation(BuildContext context, int index) {
    Navigator.pop(context);
    onItemTapped(index);
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    final isDark = themeProvider.isDarkMode(context);
    final l10n = AppLocalizations.of(context)!;

    final surface = isDark ? AppColors.darkSurface : AppColors.surfaceColor;
    final border = isDark ? AppColors.darkBorder : AppColors.borderColor;
    final primary = isDark ? AppColors.darkPrimary : AppColors.primaryColor;
    final primarySoft =
        isDark ? AppColors.darkPrimarySoft : AppColors.primarySoft;
    final textPrimary =
        isDark ? AppColors.textDarkPrimary : AppColors.textPrimary;
    final textSecondary =
        isDark ? AppColors.textDarkSecondary : AppColors.textSecondary;
    final danger = isDark ? AppColors.dangerDark : AppColors.dangerLight;

    return Drawer(
      backgroundColor: surface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
      child: Container(
        decoration: BoxDecoration(
          color: surface,
          border: Border(right: BorderSide(color: border, width: 1)),
        ),
        child: SafeArea(
          child: Consumer2<UserProvider, TenantProvider>(
            builder: (context, userProvider, tenantProvider, _) {
              final roles = userProvider.roles;
              final isSuperiorAdmin = roles.contains('superior_admin');
              final isPlanAdmin = roles.contains('plan_admin');
              final isDevAdmin = roles.contains('development_admin');
              final isGradeAdmin = roles.contains('grade_admin');
              final isAttendanceAdmin = roles.contains('attendance_admin');
              final isLibraryAdmin = roles.contains('library_admin');
              final isContentAdmin = roles.contains('learning_admin') ||
                  roles.contains('post_admin') ||
                  roles.contains('admin') ||
                  userProvider.canManagePublicPosts;
              final isSystemAdmin = userProvider.isSystemAdmin;
              final allowedScreens = userProvider.allowedScreens;

              final showPeopleGroup = isSuperiorAdmin ||
                  isDevAdmin ||
                  allowedScreens.any(
                    (s) => [
                      'USER_LIST',
                      'MEMBER_ACCOUNT_ADJUSTMENT',
                      'MANAGE_FAMILY_LINKS',
                      'MEMBER_DEVELOPMENT',
                    ].contains(s),
                  );

              final showDepartmentGroup = isSuperiorAdmin ||
                  isPlanAdmin ||
                  isGradeAdmin ||
                  isAttendanceAdmin ||
                  isLibraryAdmin ||
                  isContentAdmin ||
                  allowedScreens.any(
                    (s) => [
                      'ATTENDANCE_MANAGEMENT',
                      'ATTENDANCE_SUMMARY',
                      'ACADEMIC_MANAGEMENT',
                      'LIBRARY_MANAGEMENT',
                      'PLAN_MANAGEMENT',
                    ].contains(s),
                  );

              final showGovernanceGroup = isSuperiorAdmin ||
                  allowedScreens.any(
                    (s) => [
                      'ADMIN_HUB',
                      'PERMISSIONS_AND_SCREENS',
                      'AUDIT_REPORT',
                    ].contains(s),
                  );

              final profile = userProvider.userProfile;
              final fullName =
                  (profile?['full_name']?.toString().trim().isNotEmpty ?? false)
                      ? profile!['full_name'].toString().trim()
                      : l10n.commonGuest;
              final memberId = profile?['member_id']?.toString().trim() ?? '';
              final schoolName = tenantProvider.currentTenant?.name ??
                  l10n.privateHomepageSundaySchool;
              final avatarUrl = (userProvider.avatarUrl ?? '').trim();

              return Column(
                children: [
                  _buildDrawerHeader(
                    context: context,
                    fullName: fullName,
                    schoolName: schoolName,
                    memberId: memberId,
                    avatarUrl: avatarUrl,
                    isDark: isDark,
                    primary: primary,
                    primarySoft: primarySoft,
                    textPrimary: textPrimary,
                    textSecondary: textSecondary,
                    border: border,
                  ),
                  Expanded(
                    child: ListView(
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(12, 8, 12, 16),
                      children: [
                        _buildSectionHeader(
                          l10n.drawerMainMenu,
                          textSecondary,
                          border,
                        ),
                        _buildDrawerItem(
                          context,
                          icon: Icons.home_outlined,
                          activeIcon: Icons.home_rounded,
                          title: 'ዋና ገጽ',
                          isSelected: selectedIndex == 0,
                          onTap: () => _handleNavigation(context, 0),
                        ),
                        _buildDrawerItem(
                          context,
                          icon: Icons.forum_outlined,
                          activeIcon: Icons.forum_rounded,
                          title: 'መልዕክት',
                          isSelected: selectedIndex == 1,
                          onTap: () => _handleNavigation(context, 1),
                        ),
                        _buildDrawerItem(
                          context,
                          icon: Icons.menu_book_outlined,
                          activeIcon: Icons.menu_book_rounded,
                          title: 'ትምህርት',
                          isSelected: selectedIndex == 2,
                          onTap: () => _handleNavigation(context, 2),
                        ),
                        _buildDrawerItem(
                          context,
                          icon: Icons.person_outline_rounded,
                          activeIcon: Icons.person_rounded,
                          title: 'መገለጫ',
                          isSelected: selectedIndex == 3,
                          onTap: () => _handleNavigation(context, 3),
                        ),

                        // System Admin
                        if (isSystemAdmin) ...[
                          _buildSectionHeader(
                            l10n.drawerSystemAdmin,
                            textSecondary,
                            border,
                          ),
                          _buildDrawerItem(
                            context,
                            icon: Icons.dashboard_outlined,
                            title: l10n.drawerSystemDashboard,
                            onTap: () => _pushScreen(
                              context,
                              const SystemAdminDashboard(),
                            ),
                          ),
                          _buildDrawerItem(
                            context,
                            icon: Icons.account_balance_outlined,
                            title: l10n.drawerSchoolsManagement,
                            onTap: () => _pushScreen(
                              context,
                              const SchoolsListScreen(),
                            ),
                          ),
                          _buildDrawerItem(
                            context,
                            icon: Icons.groups_outlined,
                            title: l10n.drawerUserManagement,
                            onTap: () => _pushScreen(
                              context,
                              const UserManagementScreen(),
                            ),
                          ),
                          _buildDrawerItem(
                            context,
                            icon: Icons.manage_accounts_outlined,
                            title: l10n.drawerMemberManagementCockpit,
                            onTap: () => _pushScreen(
                              context,
                              const MemberManagementCockpit(),
                            ),
                          ),
                          _buildDrawerItem(
                            context,
                            icon: Icons.admin_panel_settings_outlined,
                            title: l10n.drawerPermissionsAndScreens,
                            onTap: () => _pushScreen(
                              context,
                              const SuperAdminDashboardScreen(),
                            ),
                          ),
                          _buildDrawerItem(
                            context,
                            icon: Icons.tune_rounded,
                            title: l10n.drawerProfileTemplateEditor,
                            onTap: () => _pushScreen(
                              context,
                              const ProfileTemplateBuilderScreen(),
                            ),
                          ),
                          _buildDrawerItem(
                            context,
                            icon: Icons.insights_rounded,
                            title: l10n.drawerUserActivity,
                            onTap: () => _pushScreen(
                              context,
                              const UserActivityScreen(),
                            ),
                          ),
                          _buildDrawerItem(
                            context,
                            icon: Icons.analytics_outlined,
                            title: l10n.drawerPlatformAnalytics,
                            onTap: () => _pushScreen(
                              context,
                              const PlatformAnalyticsScreen(),
                            ),
                          ),
                          _buildDrawerItem(
                            context,
                            icon: Icons.verified_user_outlined,
                            title: l10n.drawerSystemAudit,
                            onTap: () => _pushScreen(
                              context,
                              const AuditLogsScreen(),
                            ),
                          ),
                          _buildDrawerItem(
                            context,
                            icon: Icons.settings_outlined,
                            title: l10n.drawerSystemSettings,
                            onTap: () => _pushScreen(
                              context,
                              const SystemSettingsScreen(),
                            ),
                          ),
                        ],

                        // Group 1: People & Family
                        if (showPeopleGroup) ...[
                          _buildSectionHeader(
                            'አባላት እና ቤተሰብ',
                            textSecondary,
                            border,
                          ),
                          if (isSuperiorAdmin ||
                              allowedScreens.contains('USER_LIST') ||
                              allowedScreens
                                  .contains('MEMBER_ACCOUNT_ADJUSTMENT'))
                            _buildDrawerItem(
                              context,
                              icon: Icons.manage_accounts_outlined,
                              title: 'የአባላት አስተዳደር',
                              onTap: () => _pushScreen(
                                context,
                                const MemberManagementCockpit(),
                              ),
                            ),
                          if (isSuperiorAdmin ||
                              allowedScreens.contains('MANAGE_FAMILY_LINKS'))
                            _buildDrawerItem(
                              context,
                              icon: Icons.family_restroom_rounded,
                              title: l10n.drawerManageFamilyLinks,
                              onTap: () => _pushScreen(
                                context,
                                const ManageFamilyLinksScreen(),
                              ),
                            ),
                          if (isDevAdmin ||
                              isSuperiorAdmin ||
                              allowedScreens.contains('MEMBER_DEVELOPMENT'))
                            _buildDrawerItem(
                              context,
                              icon: Icons.trending_up_rounded,
                              title: l10n.drawerMemberDevelopment,
                              onTap: () => _pushScreen(
                                context,
                                const MemberDevelopmentHubScreen(),
                              ),
                            ),
                        ],

                        // Group 2: Department Operations
                        if (showDepartmentGroup) ...[
                          _buildSectionHeader(
                            'የክፍል አገልግሎቶች',
                            textSecondary,
                            border,
                          ),
                          if (isAttendanceAdmin ||
                              isSuperiorAdmin ||
                              allowedScreens.contains('ATTENDANCE_MANAGEMENT'))
                            _buildDrawerItem(
                              context,
                              icon: Icons.event_available_rounded,
                              title: l10n.drawerAttendanceManagement,
                              onTap: () => _pushScreen(
                                context,
                                const AttendanceScreen(),
                              ),
                            ),
                          if (isAttendanceAdmin ||
                              isSuperiorAdmin ||
                              allowedScreens.contains('ATTENDANCE_SUMMARY'))
                            _buildDrawerItem(
                              context,
                              icon: Icons.bar_chart_rounded,
                              title: l10n.drawerAttendanceSummary,
                              onTap: () => _pushScreen(
                                context,
                                const AttendanceSummaryScreen(),
                              ),
                            ),
                          if (isGradeAdmin ||
                              isSuperiorAdmin ||
                              allowedScreens.contains('ACADEMIC_MANAGEMENT'))
                            _buildDrawerItem(
                              context,
                              icon: Icons.grading_rounded,
                              title: l10n.drawerAcademicManagement,
                              onTap: () => _pushScreen(
                                context,
                                const GradeManagementScreen(),
                              ),
                            ),
                          if (isLibraryAdmin ||
                              isSuperiorAdmin ||
                              allowedScreens.contains('LIBRARY_MANAGEMENT'))
                            _buildDrawerItem(
                              context,
                              icon: Icons.local_library_outlined,
                              title: l10n.drawerLibraryManagement,
                              onTap: () => _pushScreen(
                                context,
                                const LibraryManagementScreen(),
                              ),
                            ),
                          if (isPlanAdmin ||
                              isSuperiorAdmin ||
                              allowedScreens.contains('PLAN_MANAGEMENT'))
                            _buildDrawerItem(
                              context,
                              icon: Icons.assignment_outlined,
                              title: l10n.drawerPlanManagement,
                              onTap: () => _pushScreen(
                                context,
                                const PlanControlScreen(),
                              ),
                            ),
                          if (isSuperiorAdmin || isContentAdmin)
                            _buildDrawerItem(
                              context,
                              icon: Icons.article_outlined,
                              title: 'ይዘት እና ጽሑፎች',
                              onTap: () => _pushScreen(
                                context,
                                const ContentManagementHubScreen(),
                              ),
                            ),
                        ],

                        // Group 3: School Governance
                        if (showGovernanceGroup) ...[
                          _buildSectionHeader(
                            'የት/ቤት አስተዳደር',
                            textSecondary,
                            border,
                          ),
                          if (isSuperiorAdmin)
                            _buildDrawerItem(
                              context,
                              icon: Icons.how_to_vote_outlined,
                              title: 'የማጽደቂያ ጥያቄዎች',
                              onTap: () => _pushScreen(
                                context,
                                const ApprovalInboxScreen(),
                              ),
                            ),
                          if (isSuperiorAdmin)
                            _buildDrawerItem(
                              context,
                              icon: Icons.account_tree_outlined,
                              title: 'የውስጠ ደንብ መዋቅር እና ሹመት',
                              onTap: () => _pushScreen(
                                context,
                                const WusiteDenibGovernanceScreen(),
                              ),
                            ),
                          if (isSuperiorAdmin ||
                              allowedScreens
                                  .contains('PERMISSIONS_AND_SCREENS'))
                            _buildDrawerItem(
                              context,
                              icon: Icons.lock_outline_rounded,
                              title: l10n.drawerPermissionsAndScreens,
                              onTap: () => _pushScreen(
                                context,
                                const SuperAdminDashboardScreen(),
                              ),
                            ),
                          if (isSuperiorAdmin ||
                              allowedScreens.contains('ADMIN_HUB'))
                            _buildDrawerItem(
                              context,
                              icon: Icons.tune_rounded,
                              title: 'የመገለጫ ቅንብር',
                              onTap: () => _pushScreen(
                                context,
                                const ProfileSetupHubScreen(),
                              ),
                            ),
                          if (isSuperiorAdmin ||
                              allowedScreens.contains('AUDIT_REPORT'))
                            _buildDrawerItem(
                              context,
                              icon: Icons.policy_outlined,
                              title: 'ኦዲት እና ታሪክ',
                              onTap: () => _pushScreen(
                                context,
                                const SchoolAuditHubScreen(),
                              ),
                            ),
                          if (isSuperiorAdmin)
                            _buildDrawerItem(
                              context,
                              icon: Icons.delete_sweep_outlined,
                              title: 'መጣያ (የተሰረዙ)',
                              onTap: () => _pushScreen(
                                context,
                                const TrashScreen(),
                              ),
                            ),
                        ],

                        // Personal Info
                        _buildSectionHeader(
                          l10n.settingsUserInfo,
                          textSecondary,
                          border,
                        ),
                        _buildDrawerItem(
                          context,
                          icon: Icons.notifications_outlined,
                          title: 'ማሳወቂያዎች',
                          onTap: () => _pushScreen(
                            context,
                            const NotificationsScreen(),
                          ),
                        ),
                        _buildDrawerItem(
                          context,
                          icon: Icons.history_rounded,
                          title: l10n.attendanceHistoryTitle,
                          onTap: () => _pushScreen(
                            context,
                            const UserAttendanceHistoryScreen(),
                          ),
                        ),
                        _buildDrawerItem(
                          context,
                          icon: Icons.family_restroom_rounded,
                          title: l10n.drawerFamilyStatus,
                          onTap: () => _pushScreen(
                            context,
                            const FamilyViewScreen(),
                          ),
                        ),

                        // Application
                        _buildSectionHeader(
                          l10n.drawerApplication,
                          textSecondary,
                          border,
                        ),
                        _buildDrawerItem(
                          context,
                          icon: Icons.settings_outlined,
                          title: l10n.settingsTitle,
                          onTap: () {
                            Navigator.pop(context);
                            context.push('/settings');
                          },
                        ),
                        _buildDrawerItem(
                          context,
                          icon: Icons.info_outline_rounded,
                          title: l10n.drawerAboutUs,
                          onTap: () => _pushScreen(
                            context,
                            const AboutUsScreen(),
                          ),
                        ),
                        _buildDrawerItem(
                          context,
                          icon: Icons.public_rounded,
                          title: l10n.drawerSocialMedia,
                          onTap: () => _pushScreen(
                            context,
                            const AmdePlatform(),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Anchored Footer (Theme Toggle + Logout)
                  Container(
                    padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
                    decoration: BoxDecoration(
                      border: Border(top: BorderSide(color: border)),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: InkWell(
                            borderRadius: BorderRadius.circular(11),
                            onTap: () => themeProvider.toggleTheme(),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 9,
                              ),
                              decoration: BoxDecoration(
                                color: isDark
                                    ? AppColors.darkSurface2
                                    : AppColors.surfaceMuted,
                                borderRadius: BorderRadius.circular(11),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    isDark
                                        ? Icons.light_mode_outlined
                                        : Icons.dark_mode_outlined,
                                    size: 17,
                                    color: textPrimary,
                                  ),
                                  const SizedBox(width: 6),
                                  Flexible(
                                    child: Text(
                                      isDark ? 'ብርሃን' : 'ጨለማ',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: GoogleFonts.notoSansEthiopic(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: textPrimary,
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
                            borderRadius: BorderRadius.circular(11),
                            onTap: () {
                              HapticFeedback.mediumImpact();
                              Navigator.pop(context);
                              context.read<UserProvider>().handleLogout();
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 9,
                              ),
                              decoration: BoxDecoration(
                                color: danger.withValues(
                                  alpha: isDark ? 0.16 : 0.1,
                                ),
                                borderRadius: BorderRadius.circular(11),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.logout_rounded,
                                    size: 17,
                                    color: danger,
                                  ),
                                  const SizedBox(width: 6),
                                  Flexible(
                                    child: Text(
                                      l10n.settingsLogout,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: GoogleFonts.notoSansEthiopic(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        color: danger,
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
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildDrawerHeader({
    required BuildContext context,
    required String fullName,
    required String schoolName,
    required String memberId,
    required String avatarUrl,
    required bool isDark,
    required Color primary,
    required Color primarySoft,
    required Color textPrimary,
    required Color textSecondary,
    required Color border,
  }) {
    final gold = isDark ? AppColors.accentDark : AppColors.accentColor;
    final hasImage = avatarUrl.isNotEmpty;
    final initial =
        fullName.isNotEmpty ? fullName.characters.first.toUpperCase() : 'አ';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 12, 14, 18),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: border)),
      ),
      child: Column(
        children: [
          // Top Back & Close (×) bar for quick dismiss on mobile & desktop
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              InkWell(
                borderRadius: BorderRadius.circular(10),
                onTap: () {
                  HapticFeedback.selectionClick();
                  Navigator.of(context).pop();
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 6,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.arrow_back_rounded,
                        size: 18,
                        color: textSecondary,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'ተመለስ',
                        style: GoogleFonts.notoSansEthiopic(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              InkWell(
                borderRadius: BorderRadius.circular(10),
                onTap: () {
                  HapticFeedback.selectionClick();
                  Navigator.of(context).pop();
                },
                child: Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: isDark
                        ? AppColors.darkSurface2
                        : AppColors.surfaceMuted,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: border),
                  ),
                  child: Icon(
                    Icons.close_rounded,
                    size: 18,
                    color: textPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Container(
                width: 56,
                height: 56,
                padding: const EdgeInsets.all(2),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: gold.withValues(alpha: 0.75),
                    width: 1.5,
                  ),
                ),
                child: CircleAvatar(
                  backgroundColor: primarySoft,
                  child: ClipOval(
                    child: hasImage
                        ? Image.network(
                            avatarUrl,
                            width: 52,
                            height: 52,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Text(
                              initial,
                              style: GoogleFonts.notoSerifEthiopic(
                                fontSize: 22,
                                fontWeight: FontWeight.w700,
                                color: primary,
                              ),
                            ),
                          )
                        : Text(
                            initial,
                            style: GoogleFonts.notoSerifEthiopic(
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                              color: primary,
                            ),
                          ),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      fullName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.notoSerifEthiopic(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: textPrimary,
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
                    if (memberId.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2.5,
                        ),
                        decoration: BoxDecoration(
                          color: primarySoft,
                          borderRadius: BorderRadius.circular(99),
                        ),
                        child: Text(
                          memberId,
                          style: TextStyle(
                            fontFamily: 'monospace',
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            color: primary,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title, Color textColor, Color border) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 18, 10, 8),
      child: Row(
        children: [
          Text(
            title,
            style: GoogleFonts.notoSansEthiopic(
              color: textColor,
              fontWeight: FontWeight.w700,
              fontSize: 10.5,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(child: Divider(color: border, thickness: 0.8)),
        ],
      ),
    );
  }

  Widget _buildDrawerItem(
    BuildContext context, {
    required IconData icon,
    IconData? activeIcon,
    required String title,
    VoidCallback? onTap,
    bool isSelected = false,
  }) {
    final isDark = context.watch<ThemeProvider>().isDarkMode(context);
    final primary = isDark ? AppColors.darkPrimary : AppColors.primaryColor;
    final primarySoft =
        isDark ? AppColors.darkPrimarySoft : AppColors.primarySoft;
    final textPrimary =
        isDark ? AppColors.textDarkPrimary : AppColors.textPrimary;
    final textSecondary =
        isDark ? AppColors.textDarkSecondary : AppColors.textSecondary;

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 2),
      decoration: BoxDecoration(
        color: isSelected ? primarySoft : Colors.transparent,
        borderRadius: BorderRadius.circular(11),
      ),
      child: ListTile(
        dense: true,
        visualDensity: VisualDensity.compact,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(11)),
        leading: Icon(
          isSelected ? (activeIcon ?? icon) : icon,
          size: 20,
          color: isSelected ? primary : textSecondary,
        ),
        title: Text(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: GoogleFonts.notoSansEthiopic(
            fontSize: 13.5,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            color: isSelected ? primary : textPrimary,
          ),
        ),
        trailing: isSelected
            ? Container(
                width: 4,
                height: 16,
                decoration: BoxDecoration(
                  color: primary,
                  borderRadius: BorderRadius.circular(4),
                ),
              )
            : null,
        onTap: () {
          HapticFeedback.selectionClick();
          onTap?.call();
        },
      ),
    );
  }
}
