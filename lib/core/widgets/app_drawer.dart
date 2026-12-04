import 'package:amde_haymanot_abalat_guday/features/admin/presentation/admin_edit_user.dart';
import 'package:amde_haymanot_abalat_guday/features/admin/presentation/admin_hub_screen.dart';

import 'package:amde_haymanot_abalat_guday/features/attendance/presentation/grade_attendance_audit.dart';
import 'package:amde_haymanot_abalat_guday/features/family/presentation/manage_family_screen.dart';
import 'package:amde_haymanot_abalat_guday/features/admin/presentation/member_management_cockpit.dart';
import 'package:amde_haymanot_abalat_guday/features/admin/presentation/profile_template_builder.dart';
import 'package:amde_haymanot_abalat_guday/features/admin/presentation/student_list.dart';
import 'package:amde_haymanot_abalat_guday/core/providers/user_provider.dart';
import 'package:amde_haymanot_abalat_guday/core/providers/tenant_provider.dart';
import 'package:amde_haymanot_abalat_guday/features/admin/presentation/permission_management.dart';
import 'package:amde_haymanot_abalat_guday/features/activities/presentation/activity_screen.dart';
import 'package:amde_haymanot_abalat_guday/features/attendance/presentation/attendance_manager.dart';
import 'package:amde_haymanot_abalat_guday/features/attendance/presentation/attendance_summary_screen.dart';
import 'package:amde_haymanot_abalat_guday/features/family/presentation/family_view_screen.dart';
import 'package:amde_haymanot_abalat_guday/features/grades/presentation/grade_management_screen.dart';
import 'package:amde_haymanot_abalat_guday/features/library/presentation/library_director_screen.dart';
import 'package:amde_haymanot_abalat_guday/features/plans/presentation/plan_management_screen.dart';
import 'package:amde_haymanot_abalat_guday/features/activities/presentation/private_space_screen.dart';
import 'package:amde_haymanot_abalat_guday/features/system_admin/presentation/system_audit_logs_screen.dart';
import 'package:amde_haymanot_abalat_guday/features/system_admin/presentation/system_admin_dashboard.dart';
import 'package:amde_haymanot_abalat_guday/features/system_admin/presentation/platform_analytics_screen.dart';
import 'package:amde_haymanot_abalat_guday/features/system_admin/presentation/schools_list_screen.dart';
import 'package:amde_haymanot_abalat_guday/features/system_admin/presentation/system_settings_screen.dart';
import 'package:amde_haymanot_abalat_guday/features/profile/presentation/about_us_screen.dart';
import 'package:amde_haymanot_abalat_guday/features/profile/presentation/amde_platform_screen.dart';
import 'package:amde_haymanot_abalat_guday/features/profile/presentation/user_attendance_history.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax/iconsax.dart';
import 'package:provider/provider.dart';
import 'package:amde_haymanot_abalat_guday/l10n/app_localizations.dart';
import 'package:amde_haymanot_abalat_guday/core/providers/theme_provider.dart';
import 'dart:ui';
import 'package:flutter/services.dart';

// --- UI Theme Constants ---
const Color premiumDark = Color(0xFF0F172A);
const Color premiumGold = Color(0xFFC5A059);

class AppDrawer extends StatelessWidget {
  final int selectedIndex;
  final Function(int) onItemTapped;

  const AppDrawer(
      {super.key, required this.selectedIndex, required this.onItemTapped});

  void _pushScreen(BuildContext context, Widget screen) {
    Navigator.pop(context); // Close the drawer first
    Navigator.push(context, MaterialPageRoute(builder: (context) => screen));
  }

  void _handleNavigation(BuildContext context, int index) {
    Navigator.pop(context); // Close the drawer first
    onItemTapped(index);
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDark = themeProvider.isDarkMode(context);
    final primaryColor = Theme.of(context).primaryColor;
    final l10n = AppLocalizations.of(context)!;

    return Drawer(
      backgroundColor: Colors.transparent, // Required for glassmorphism
      elevation: 0,
      child: Stack(
        children: [
          // Glass Backdrop
          Positioned.fill(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: isDark
                        ? [
                            const Color(0xFF151D2F).withValues(alpha: 0.95),
                            const Color(0xFF0F172A).withValues(alpha: 0.98),
                            const Color(0xFF0B0F19),
                          ]
                        : [
                            Colors.white,
                            const Color(0xFFF8FAFC),
                            const Color(0xFFF1F5F9),
                          ],
                    stops: const [0.0, 0.6, 1.0],
                  ),
                  border: Border(
                    right: BorderSide(
                      color: isDark
                          ? Colors.white10
                          : Colors.black.withValues(alpha: 0.05),
                      width: 1,
                    ),
                  ),
                ),
              ),
            ),
          ),
          // Content
          SafeArea(
            child: Consumer2<UserProvider, TenantProvider>(
              builder: (context, userProvider, tenantProvider, child) {
                final List<String> roles = userProvider.roles;
                final bool isSuperiorAdmin = roles.contains('superior_admin');
                final bool isPlanAdmin = roles.contains('plan_admin');
                final bool isDevAdmin = roles.contains('development_admin');
                final bool isGradeAdmin = roles.contains('grade_admin');
                final bool isAttendanceAdmin =
                    roles.contains('attendance_admin');
                final bool isLibraryAdmin = roles.contains('library_admin');
                final bool isSystemAdmin = userProvider.isSystemAdmin;

                final List<String> allowedScreens = userProvider.allowedScreens;

                // Simplified check for Admin Tools section visibility
                final bool showAdminTools = isSuperiorAdmin ||
                    isPlanAdmin ||
                    isDevAdmin ||
                    isGradeAdmin ||
                    isAttendanceAdmin ||
                    isLibraryAdmin ||
                    allowedScreens.any((s) => [
                          'ATTENDANCE_MANAGEMENT',
                          'ATTENDANCE_SUMMARY',
                          'ACADEMIC_MANAGEMENT',
                          'LIBRARY_MANAGEMENT',
                          'PLAN_MANAGEMENT',
                          'MEMBER_DEVELOPMENT',
                          'USER_LIST'
                        ].contains(s));

                final String fullName =
                    userProvider.userProfile?['full_name'] ?? l10n.commonGuest;
                final String schoolName = tenantProvider.currentTenant?.name ??
                    l10n.privateHomepageSundaySchool;
                final String avatarUrl = userProvider.avatarUrl ?? '';

                final dynamic userProfile = userProvider.userProfile;
                final String userIdentifier = userProfile?['id']?.toString() ??
                    userProfile?['user_id']?.toString() ??
                    fullName.hashCode.toString();

                return Column(
                  children: [
                    _buildDrawerHeader(context, fullName, schoolName, avatarUrl,
                        userIdentifier),
                    Expanded(
                      child: Theme(
                        data: Theme.of(context).copyWith(
                          dividerColor: Colors.transparent,
                          expansionTileTheme: ExpansionTileThemeData(
                            iconColor: primaryColor,
                            collapsedIconColor:
                                isDark ? Colors.white60 : Colors.black45,
                            textColor: isDark ? Colors.white : Colors.black87,
                          ),
                        ),
                        child: ListView(
                          physics: const BouncingScrollPhysics(),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 8),
                          children: [
                            _buildSectionHeader(context, l10n.drawerMainMenu),
                            // Main Navigation
                            _buildDrawerItem(context,
                                icon: Iconsax.home_2,
                                title: l10n.homePageTitle,
                                isSelected: selectedIndex == 0,
                                onTap: () => _handleNavigation(context, 0)),
                            _buildDrawerItem(context,
                                icon: Iconsax.cloud_connection,
                                title: l10n.managementPageTitle,
                                isSelected: selectedIndex == 1,
                                onTap: () => _handleNavigation(context, 1)),
                            _buildDrawerItem(context,
                                icon: Iconsax.teacher,
                                title: l10n.learningPageTitle,
                                isSelected: selectedIndex == 2,
                                onTap: () => _handleNavigation(context, 2)),
                            _buildDrawerItem(context,
                                icon: Iconsax.user,
                                title: l10n.profilePageTitle,
                                isSelected: selectedIndex == 3,
                                onTap: () => _handleNavigation(context, 3)),
                            const Divider(height: 32, thickness: 0.5),

                            // System Admin section
                            if (isSystemAdmin) ...[
                              _buildSectionHeader(
                                  context, l10n.drawerSystemAdmin),
                              _buildDrawerItem(context,
                                  icon: Iconsax.category,
                                  title: l10n.drawerSystemDashboard,
                                  onTap: () => _pushScreen(
                                      context, const SystemAdminDashboard())),
                              _buildDrawerItem(context,
                                  icon: Iconsax.teacher,
                                  title: l10n.drawerSchoolsManagement,
                                  onTap: () => _pushScreen(
                                      context, const SchoolsListScreen())),
                              _buildDrawerItem(context,
                                  icon: Iconsax.people,
                                  title: l10n.drawerUserManagement,
                                  onTap: () => _pushScreen(
                                      context, const UserManagementScreen())),
                              _buildDrawerItem(context,
                                  icon: Iconsax.user_octagon,
                                  title: l10n.drawerMemberManagementCockpit,
                                  onTap: () => _pushScreen(context,
                                      const MemberManagementCockpit())),
                              _buildDrawerItem(context,
                                  icon: Iconsax.lock,
                                  title: l10n.drawerPermissionsAndScreens,
                                  onTap: () => _pushScreen(context,
                                      const SuperAdminDashboardScreen())),
                              _buildDrawerItem(context,
                                  icon: Iconsax.edit_2,
                                  title: l10n.drawerProfileTemplateEditor,
                                  onTap: () => _pushScreen(context,
                                      const ProfileTemplateBuilderScreen())),
                              _buildDrawerItem(context,
                                  icon: Iconsax.activity,
                                  title: l10n.drawerUserActivity,
                                  onTap: () => _pushScreen(
                                      context, const UserActivityScreen())),
                              _buildDrawerItem(context,
                                  icon: Iconsax.activity,
                                  title: l10n.drawerPlatformAnalytics,
                                  onTap: () => _pushScreen(context,
                                      const PlatformAnalyticsScreen())),
                              _buildDrawerItem(context,
                                  icon: Iconsax.security,
                                  title: l10n.drawerSystemAudit,
                                  onTap: () => _pushScreen(
                                      context, const AuditLogsScreen())),
                              _buildDrawerItem(context,
                                  icon: Iconsax.setting_2,
                                  title: l10n.drawerSystemSettings,
                                  onTap: () => _pushScreen(
                                      context, const SystemSettingsScreen())),
                            ],

                            // Admin Tools
                            if (showAdminTools) ...[
                              _buildSectionHeader(
                                  context, l10n.drawerAdminTools),
                              if (isAttendanceAdmin ||
                                  isSuperiorAdmin ||
                                  allowedScreens
                                      .contains('ATTENDANCE_MANAGEMENT'))
                                _buildDrawerItem(context,
                                    icon: Iconsax.calendar_tick,
                                    title: l10n.drawerAttendanceManagement,
                                    onTap: () => _pushScreen(
                                        context, const AttendanceScreen())),
                              if (isAttendanceAdmin ||
                                  isSuperiorAdmin ||
                                  allowedScreens.contains('ATTENDANCE_SUMMARY'))
                                _buildDrawerItem(context,
                                    icon: Iconsax.chart_square,
                                    title: l10n.drawerAttendanceSummary,
                                    onTap: () => _pushScreen(context,
                                        const AttendanceSummaryScreen())),
                              if (isGradeAdmin ||
                                  isSuperiorAdmin ||
                                  allowedScreens
                                      .contains('ACADEMIC_MANAGEMENT'))
                                _buildDrawerItem(context,
                                    icon: Iconsax.document_text_1,
                                    title: l10n.drawerAcademicManagement,
                                    onTap: () => _pushScreen(context,
                                        const GradeManagementScreen())),
                              if (isLibraryAdmin ||
                                  isSuperiorAdmin ||
                                  allowedScreens.contains('LIBRARY_MANAGEMENT'))
                                _buildDrawerItem(context,
                                    icon: Iconsax.book_1,
                                    title: l10n.drawerLibraryManagement,
                                    onTap: () => _pushScreen(context,
                                        const LibraryManagementScreen())),
                              if (isPlanAdmin ||
                                  isSuperiorAdmin ||
                                  allowedScreens.contains('PLAN_MANAGEMENT'))
                                _buildDrawerItem(context,
                                    icon: Iconsax.clipboard_text,
                                    title: l10n.drawerPlanManagement,
                                    onTap: () => _pushScreen(
                                        context, const PlanControlScreen())),
                              if (isDevAdmin ||
                                  isSuperiorAdmin ||
                                  allowedScreens.contains('MEMBER_DEVELOPMENT'))
                                _buildDrawerItem(context,
                                    icon: Iconsax.user_octagon,
                                    title: l10n.drawerMemberDevelopment,
                                    onTap: () => _pushScreen(context,
                                        const MemberDevelopmentHubScreen())),
                              if (isSuperiorAdmin ||
                                  allowedScreens.contains('USER_LIST'))
                                _buildDrawerItem(context,
                                    icon: Iconsax.people,
                                    title: l10n.drawerUserList,
                                    onTap: () => _pushScreen(
                                        context, const UserManagementScreen())),
                            ],

                            // Superior Leadership
                            if ((isSuperiorAdmin ||
                                allowedScreens.any((s) => [
                                      'ADMIN_HUB',
                                      'MEMBER_ACCOUNT_ADJUSTMENT',
                                      'MANAGE_FAMILY_LINKS',
                                      'PERMISSIONS_AND_SCREENS',
                                      'AUDIT_REPORT'
                                    ].contains(s)))) ...[
                              _buildSectionHeader(
                                  context, l10n.drawerSuperiorLeadership),
                              if (isSuperiorAdmin ||
                                  allowedScreens.contains('ADMIN_HUB'))
                                _buildDrawerItem(context,
                                    icon: Iconsax.category,
                                    title: l10n.drawerAdminHub,
                                    onTap: () => _pushScreen(
                                        context, const AdminHubScreen())),
                              if (isSuperiorAdmin)
                                _buildDrawerItem(context,
                                    icon: Iconsax.user_octagon,
                                    title: l10n.drawerMemberManagementCockpit,
                                    onTap: () => _pushScreen(context,
                                        const MemberManagementCockpit())),
                              if (isSuperiorAdmin ||
                                  allowedScreens
                                      .contains('MEMBER_ACCOUNT_ADJUSTMENT'))
                                _buildDrawerItem(context,
                                    icon: Iconsax.user_edit,
                                    title: l10n.drawerMemberAccountAdjustment,
                                    onTap: () => _pushScreen(
                                        context,
                                        const AdminEditUserScreen(
                                            userId: '', userName: ''))),
                              if (isSuperiorAdmin ||
                                  allowedScreens
                                      .contains('MANAGE_FAMILY_LINKS'))
                                _buildDrawerItem(context,
                                    icon: Iconsax.people,
                                    title: l10n.drawerManageFamilyLinks,
                                    onTap: () => _pushScreen(context,
                                        const ManageFamilyLinksScreen())),
                              if (isSuperiorAdmin ||
                                  allowedScreens
                                      .contains('PERMISSIONS_AND_SCREENS'))
                                _buildDrawerItem(context,
                                    icon: Iconsax.lock,
                                    title: l10n.drawerPermissionsAndScreens,
                                    onTap: () => _pushScreen(context,
                                        const SuperAdminDashboardScreen())),
                              if (isSuperiorAdmin ||
                                  allowedScreens.contains('AUDIT_REPORT'))
                                _buildDrawerItem(context,
                                    icon: Iconsax.shield_search,
                                    title: l10n.drawerAuditReport,
                                    onTap: () => _pushScreen(
                                        context, const AuditTrailScreen())),
                            ],

                            _buildSectionHeader(context, l10n.settingsUserInfo),
                            // Personal Info
                            _buildDrawerItem(context,
                                icon: Iconsax.calendar_1,
                                title: l10n.attendanceHistoryTitle,
                                onTap: () => _pushScreen(context,
                                    const UserAttendanceHistoryScreen())),
                            _buildDrawerItem(context,
                                icon: Iconsax.people,
                                title: l10n.drawerFamilyStatus,
                                onTap: () => _pushScreen(
                                    context, const FamilyViewScreen())),

                            const Divider(height: 32, thickness: 0.5),
                            _buildSectionHeader(
                                context, l10n.drawerApplication),
                            // Application
                            _buildDrawerItem(context,
                                icon: Iconsax.setting_2,
                                title: l10n.settingsTitle, onTap: () {
                              Navigator.pop(context);
                              context.push('/settings');
                            }),
                            _buildDrawerItem(context,
                                icon: Iconsax.info_circle,
                                title: l10n.drawerAboutUs,
                                onTap: () => _pushScreen(
                                    context, const AboutUsScreen())),
                            _buildDrawerItem(context,
                                icon: Iconsax.global,
                                title: l10n.drawerSocialMedia,
                                onTap: () =>
                                    _pushScreen(context, const AmdePlatform())),
                            const Divider(height: 24, thickness: 0.5),
                            _buildDrawerItem(context,
                                icon: Iconsax.logout,
                                title: l10n.settingsLogout,
                                isDestructive: true, onTap: () {
                              HapticFeedback.mediumImpact();
                              Navigator.pop(context);
                              context.read<UserProvider>().handleLogout();
                            }),
                            const SizedBox(height: 20),
                          ],
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title) {
    final isDark = Provider.of<ThemeProvider>(context).isDarkMode(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16.0, 24.0, 16.0, 12.0),
      child: Row(
        children: [
          Text(title.toUpperCase(),
              style: GoogleFonts.outfit(
                  color: isDark ? Colors.white38 : Colors.grey.shade500,
                  fontWeight: FontWeight.w600,
                  fontSize: 10,
                  letterSpacing: 2.0)),
          const SizedBox(width: 8),
          Expanded(
            child: Divider(
              color: (isDark ? Colors.white : Colors.black)
                  .withValues(alpha: 0.05),
              thickness: 1,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDrawerHeader(BuildContext context, String fullName,
      String schoolName, String avatarUrl, String userIdentifier) {
    final bool hasImage = avatarUrl.isNotEmpty;
    final isDark = Provider.of<ThemeProvider>(context).isDarkMode(context);
    final primaryColor = Theme.of(context).primaryColor;
    final textColor = isDark ? Colors.white : Colors.black87;
    final subTextColor = isDark ? Colors.white60 : Colors.black54;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(24, 40, 24, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: primaryColor.withValues(alpha: isDark ? 0.3 : 0.1),
                      blurRadius: 15,
                      spreadRadius: 2,
                    )
                  ],
                ),
                child: CircleAvatar(
                  radius: 35,
                  backgroundColor: primaryColor.withValues(alpha: 0.1),
                  child: ClipOval(
                    child: hasImage
                        ? Image.network(
                            avatarUrl,
                            width: 70,
                            height: 70,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stack) =>
                                _buildInitials(fullName, primaryColor),
                          )
                        : _buildInitials(fullName, primaryColor),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(fullName,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.outfit(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: textColor)),
                    const SizedBox(height: 4),
                    Text(schoolName,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.outfit(
                            fontSize: 12, color: subTextColor)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Container(
            height: 1,
            width: double.infinity,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  primaryColor.withValues(alpha: 0.3),
                  primaryColor.withValues(alpha: 0.0),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInitials(String name, Color color) {
    return Text(
      name.isNotEmpty ? name[0].toUpperCase() : 'G',
      style: GoogleFonts.outfit(
          fontSize: 32, color: color, fontWeight: FontWeight.bold),
    );
  }

  Widget _buildDrawerItem(BuildContext context,
      {required IconData icon,
      required String title,
      VoidCallback? onTap,
      bool isSelected = false,
      bool isDestructive = false}) {
    final isDark = Provider.of<ThemeProvider>(context).isDarkMode(context);
    final primaryColor = Theme.of(context).primaryColor;
    final defaultTextColor =
        isDark ? Colors.white.withValues(alpha: 0.9) : Colors.black87;
    final defaultIconColor = isDark ? Colors.white60 : Colors.black45;

    final Color effectiveColor =
        isDestructive ? Colors.redAccent : primaryColor;
    final Color textColor = isSelected
        ? effectiveColor
        : (isDestructive ? effectiveColor : defaultTextColor);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
      decoration: BoxDecoration(
        color: isSelected
            ? effectiveColor.withValues(alpha: 0.12)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        visualDensity: VisualDensity.compact,
        leading: Icon(
          icon,
          size: 20,
          color: isSelected
              ? effectiveColor
              : (isDestructive ? effectiveColor : defaultIconColor),
        ),
        title: Text(title,
            style: GoogleFonts.outfit(
                fontSize: 14,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                color: textColor)),
        trailing: isSelected
            ? Container(
                width: 4,
                height: 16,
                decoration: BoxDecoration(
                  color: effectiveColor,
                  borderRadius: BorderRadius.circular(4),
                ),
              )
            : null,
        onTap: () {
          HapticFeedback.lightImpact();
          if (onTap != null) onTap();
        },
        selected: isSelected,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16),
      ),
    );
  }
}
