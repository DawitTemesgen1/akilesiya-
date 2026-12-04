// lib/admin/admin_user_management_screen.dart
// Import the Admin Hub
import 'package:amde_haymanot_abalat_guday/features/admin/presentation/admin_edit_user.dart';
import 'package:amde_haymanot_abalat_guday/features/admin/presentation/admin_hub_screen.dart';
import 'package:amde_haymanot_abalat_guday/features/admin/data/user_admin_service.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart'; // Import Google Fonts
import 'package:iconsax/iconsax.dart';
import 'package:provider/provider.dart';
import 'package:amde_haymanot_abalat_guday/core/providers/theme_provider.dart';

// --- Amharic Localization Strings for Admin User Management ---
abstract class AmharicStringsUserAdmin {
  static const String screenTitle = 'የተጠቃሚዎች አስተዳደር';
  static const String tabVerified = 'የጸደቁ';
  static const String tabPending = 'በመጠባበቅ ላይ';
  static const String settingsButton = 'ማስተካከያዎች';
  static const String loading = 'በመጫን ላይ...';
  static const String error = 'ስህተት:';
  static const String noVerifiedUsers = 'የጸደቁ ተጠቃሚዎች አልተገኙም።';
  static const String noPendingUsers = 'ለማጽደቅ የሚጠባበቁ ተጠቃሚዎች የሉም።';
  static const String noName = 'ስም የለም';
  static const String noEmail = 'ኢሜይል የለም';
  static const String verifyButton = 'አጽድቅ';
  static const String userUpdateSuccess = 'የተጠቃሚው መረጃ በተሳካ ሁኔታ ተዘምኗል።';
  static const String userUpdateFailed = 'የተጠቃሚውን መረጃ ማዘመን አልተሳካም።';
}

// --- Colors and constants ---
// Replaced by ThemeProvider
// const Color primaryColor = Color.fromARGB(255, 1, 37, 100);
// const Color accentColor = Color(0xFFC5A059);
const Color successColor = Color(0xFF198754);
const Color dangerColor = Color(0xFFDC3545);

class AdminUserManagementScreen extends StatefulWidget {
  const AdminUserManagementScreen({super.key});
  @override
  State<AdminUserManagementScreen> createState() =>
      _AdminUserManagementScreenState();
}

class _AdminUserManagementScreenState extends State<AdminUserManagementScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  // Create global keys to allow refreshing from the parent
  final GlobalKey<UserListViewState> _verifiedListKey =
      GlobalKey<UserListViewState>();
  final GlobalKey<UserListViewState> _pendingListKey =
      GlobalKey<UserListViewState>();

  // Theme Getters
  Color get primaryColor =>
      Provider.of<ThemeProvider>(context).getPrimaryColor(context);
  Color get backgroundColor =>
      Provider.of<ThemeProvider>(context).getBackgroundColor(context);
  Color get surfaceColor =>
      Provider.of<ThemeProvider>(context).getSurfaceColor(context);
  Color get onSurfaceColor =>
      Provider.of<ThemeProvider>(context).getOnSurfaceColor(context);
  Color get subtleTextColor =>
      Provider.of<ThemeProvider>(context).getSubtleTextColor(context);

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  void _refreshAllLists() {
    _verifiedListKey.currentState?.loadUsers();
    _pendingListKey.currentState?.loadUsers();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        title: Text(AmharicStringsUserAdmin.screenTitle,
            style: GoogleFonts.notoSansEthiopic(
                fontWeight: FontWeight.bold,
                color: onSurfaceColor)), // Translated
        backgroundColor: surfaceColor,
        iconTheme: IconThemeData(color: primaryColor),
        bottom: TabBar(
          controller: _tabController,
          labelColor: primaryColor,
          unselectedLabelColor: subtleTextColor,
          indicatorColor: primaryColor,
          tabs: [
            Tab(
                text: AmharicStringsUserAdmin.tabVerified,
                icon: const Icon(Iconsax.user_tick)), // Translated
            Tab(
                text: AmharicStringsUserAdmin.tabPending,
                icon: const Icon(Iconsax.user_add)) // Translated
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          UserListView(
              key: _verifiedListKey,
              isVerified: true,
              onUpdate: _refreshAllLists),
          UserListView(
              key: _pendingListKey,
              isVerified: false,
              onUpdate: _refreshAllLists),
        ],
      ),
      // --- FIX: This now navigates to the Admin Hub ---
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'admin_user_mgmt_fab', // Unique tag
        onPressed: () => Navigator.of(context)
            .push(MaterialPageRoute(builder: (_) => const AdminHubScreen())),
        label: Text(AmharicStringsUserAdmin.settingsButton,
            style: GoogleFonts.notoSansEthiopic(
                fontWeight: FontWeight.bold)), // Translated
        icon: const Icon(Iconsax.setting_3),
        backgroundColor: primaryColor,
      ),
    );
  }
}

// The UserListView widget remains the same as the previous correct version, but is included here
class UserListView extends StatefulWidget {
  final bool isVerified;
  final VoidCallback onUpdate;
  const UserListView(
      {super.key, required this.isVerified, required this.onUpdate});
  @override
  State<UserListView> createState() => UserListViewState();
}

class UserListViewState extends State<UserListView> {
  late Future<List<dynamic>> _usersFuture;

  // Theme Getters
  Color get primaryColor =>
      Provider.of<ThemeProvider>(context).getPrimaryColor(context);
  Color get backgroundColor =>
      Provider.of<ThemeProvider>(context).getBackgroundColor(context);
  Color get surfaceColor =>
      Provider.of<ThemeProvider>(context).getSurfaceColor(context);
  Color get onSurfaceColor =>
      Provider.of<ThemeProvider>(context).getOnSurfaceColor(context);
  Color get subtleTextColor =>
      Provider.of<ThemeProvider>(context).getSubtleTextColor(context);
  @override
  void initState() {
    super.initState();
    loadUsers();
  }

  void loadUsers() {
    setState(() {
      _usersFuture = UserAdminService.getUsers(isVerified: widget.isVerified)
          .then((res) => res['success'] == true
              ? res['data']
              : throw Exception(res['message']));
    });
  }

  Future<void> _verifyUser(String userId) async {
    final result = await UserAdminService.verifyUser(userId);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(
              result['message'] ??
                  (result['success'] == true
                      ? AmharicStringsUserAdmin.userUpdateSuccess
                      : AmharicStringsUserAdmin.userUpdateFailed),
              style: GoogleFonts.notoSansEthiopic()), // Translated fallback
          backgroundColor:
              result['success'] == true ? successColor : dangerColor));
      if (result['success'] == true) widget.onUpdate();
    }
  }

  void _navigateToEditScreen(
      BuildContext context, String userId, String userName) {
    Navigator.of(context)
        .push(
      MaterialPageRoute(
          builder: (_) =>
              AdminEditUserScreen(userId: userId, userName: userName)),
    )
        .then((didUpdate) {
      if (didUpdate == true) widget.onUpdate();
    });
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<dynamic>>(
      future: _usersFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Center(
              child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                CircularProgressIndicator(color: primaryColor),
                const SizedBox(height: 10),
                Text(AmharicStringsUserAdmin.loading,
                    style: GoogleFonts.notoSansEthiopic(color: primaryColor))
              ])); // Translated
        }
        if (snapshot.hasError) {
          return Center(
              child: Text("${AmharicStringsUserAdmin.error} ${snapshot.error}",
                  style: GoogleFonts.notoSansEthiopic(
                      color: subtleTextColor))); // Translated
        }
        final users = snapshot.data ?? [];
        if (users.isEmpty) {
          return Center(
              child: Text(
                  widget.isVerified
                      ? AmharicStringsUserAdmin.noVerifiedUsers // Translated
                      : AmharicStringsUserAdmin.noPendingUsers, // Translated
                  style: GoogleFonts.notoSansEthiopic(color: subtleTextColor)));
        }

        return RefreshIndicator(
          onRefresh: () async => loadUsers(),
          child: ListView.builder(
            itemCount: users.length,
            itemBuilder: (context, index) {
              final user = users[index];
              return Card(
                elevation: 2,
                margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Material(
                  color: surfaceColor,
                  borderRadius: BorderRadius.circular(12),
                  child: ListTile(
                    leading: CircleAvatar(
                        backgroundColor: primaryColor,
                        child: Text(user['full_name']?[0] ?? '?',
                            style: GoogleFonts.notoSansEthiopic(
                                color: Colors.white))),
                    title: Text(
                        user['full_name'] ?? AmharicStringsUserAdmin.noName,
                        style: GoogleFonts.notoSansEthiopic(
                            color: onSurfaceColor)), // Translated
                    subtitle: Text(
                        (user['member_id']?.toString().isNotEmpty == true)
                            ? user['member_id'].toString()
                            : (user['email'] ?? AmharicStringsUserAdmin.noEmail),
                        style: GoogleFonts.notoSansEthiopic(
                            color: subtleTextColor)), // Translated
                    trailing: widget.isVerified
                        ? Icon(
                            user['is_active'] == 1
                                ? Iconsax.unlock
                                : Iconsax.lock,
                            color: user['is_active'] == 1
                                ? successColor
                                : dangerColor)
                        : ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: primaryColor,
                              foregroundColor: Colors.white,
                            ),
                            onPressed: () => _verifyUser(user['id']),
                            child: Text(AmharicStringsUserAdmin.verifyButton,
                                style: GoogleFonts
                                    .notoSansEthiopic())), // Translated
                    onTap: () => widget.isVerified
                        ? _navigateToEditScreen(
                            context, user['id'], user['full_name'])
                        : null,
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}
