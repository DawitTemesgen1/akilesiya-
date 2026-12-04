import 'package:amde_haymanot_abalat_guday/core/constants/app_colors.dart';
import 'package:amde_haymanot_abalat_guday/features/grades/data/grade_service.dart';
import 'package:amde_haymanot_abalat_guday/features/home/presentation/home_screen.dart';
import 'package:amde_haymanot_abalat_guday/features/profile/presentation/upload_avatar_screen.dart';
import 'package:flutter/material.dart';
import 'dart:developer' as developer;
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:amde_haymanot_abalat_guday/l10n/app_localizations.dart';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:image_picker/image_picker.dart';
import 'package:percent_indicator/percent_indicator.dart';

import 'package:amde_haymanot_abalat_guday/core/providers/profile_config_provider.dart';
import 'package:amde_haymanot_abalat_guday/core/providers/user_provider.dart';
import 'package:amde_haymanot_abalat_guday/core/providers/theme_provider.dart';

import 'package:amde_haymanot_abalat_guday/features/profile/data/profile_service.dart';
import 'package:amde_haymanot_abalat_guday/shared/models/etcalendar.dart';
import 'package:amde_haymanot_abalat_guday/features/profile/presentation/edit_profile_sheet.dart';

import 'package:amde_haymanot_abalat_guday/features/profile/presentation/user_attendance_history.dart';

// Backwards-compatible aliases mapped to AppColors (used by legacy admin screens)
const Color kPrimaryColor = AppColors.primaryColor;
const Color kCardColor = AppColors.darkSurface;
const Color kGoldColor = AppColors.accentColor;
const Color kRedError = AppColors.dangerLight;
const Color kTextGrey = AppColors.textDarkSecondary;

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late TabController _tabController;
  final ImagePicker _picker = ImagePicker();

  Future<dynamic>? _attendanceFuture;
  Future<dynamic>? _gradesFuture;
  Future<dynamic>? _booksFuture;

  int _readingTab = 0;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_attendanceFuture == null) {
      _initializeFutures();
    }
  }

  void _initializeFutures() {
    setState(() {
      _attendanceFuture = ProfileService.getMyAttendance();
      _gradesFuture = ProfileService.getMyGrades();
      _booksFuture = ProfileService.getMyBooks();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _tabController.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    if (state == AppLifecycleState.resumed) {
      // Refresh profile data when app resumes
      _refreshAllData();
    }
  }

  Future<void> _refreshAllData() async {
    final userProvider = context.read<UserProvider>();
    final profileConfig = context.read<ProfileConfigProvider>();

    await userProvider.refreshProfile();
    await profileConfig.fetchConfig();
    _initializeFutures();
  }

  Future<void> _pickAndUploadImage() async {
    final XFile? image =
        await _picker.pickImage(source: ImageSource.gallery, imageQuality: 70);
    if (image == null || !mounted) return;
    final result = await ProfileUploadService.uploadAvatar(image);
    if (mounted && result['success'] == true) {
      context.read<UserProvider>().updateAvatar(result['data']['filename']);
    }
  }

  @override
  Widget build(BuildContext context) {
    final userProvider = context.watch<UserProvider>();
    final profileConfig = context.watch<ProfileConfigProvider>();
    final themeProvider = context.watch<ThemeProvider>();
    final l10n = AppLocalizations.of(context)!;
    final profile = userProvider.userProfile;

    // Theme colors (Lalibela Rock Light / Monolith Slate Dark)
    final isDark = themeProvider.isDarkMode(context);
    final bgColor =
        isDark ? AppColors.darkBackground : AppColors.backgroundColor;
    final surfaceColor =
        isDark ? AppColors.darkSurface : AppColors.surfaceColor;
    final primaryColor =
        isDark ? AppColors.darkPrimary : AppColors.primaryColor;
    final onPrimaryColor =
        isDark ? AppColors.darkOnPrimary : AppColors.onPrimary;
    final borderColor =
        isDark ? AppColors.darkBorder : AppColors.borderColor;
    final textColor =
        isDark ? AppColors.textDarkPrimary : AppColors.textPrimary;
    final subtleText =
        isDark ? AppColors.textDarkSecondary : AppColors.textSecondary;

    if (userProvider.isLoading || profile == null) {
      return Scaffold(
          backgroundColor: bgColor,
          body: Center(child: CircularProgressIndicator(color: primaryColor)));
    }

    developer.log("DEBUG ProfileScreen: Profile Keys: ${profile.keys.toList()}",
        name: 'ProfileScreen');
    // Custom field debugging
    for (var f in profileConfig.customFields) {
      if (f is Map) {
        final name = f['name'];
        developer.log(
            "DEBUG ProfileScreen: Checking custom field '$name' -> ${profile[name]}",
            name: 'ProfileScreen');
      }
    }

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        title: const Text(''),
        backgroundColor: bgColor,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        leading: Padding(
          padding: const EdgeInsets.only(left: 12),
          child: Center(
            child: IconButton(
              style: IconButton.styleFrom(
                backgroundColor: surfaceColor,
                side: BorderSide(color: borderColor),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(11),
                ),
                fixedSize: const Size(38, 38),
              ),
              icon: Icon(Icons.menu_rounded, color: textColor, size: 20),
              onPressed: () => HomeScreen.openDrawer(context),
            ),
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: IconButton(
              style: IconButton.styleFrom(
                backgroundColor:
                    isDark ? AppColors.darkPrimarySoft : AppColors.primarySoft,
                side: BorderSide(color: borderColor),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(11),
                ),
                fixedSize: const Size(38, 38),
              ),
              icon: Icon(
                Icons.edit_outlined,
                color: primaryColor,
                size: 19,
              ),
              tooltip: 'መገለጫ አስተካክል',
              onPressed: () => showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                backgroundColor: Colors.transparent,
                builder: (c) => const UserEditProfileScreen(),
              ).then((_) => _refreshAllData()),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: IconButton(
              style: IconButton.styleFrom(
                backgroundColor: surfaceColor,
                side: BorderSide(color: borderColor),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(11),
                ),
                fixedSize: const Size(38, 38),
              ),
              icon: Icon(
                isDark
                    ? Icons.light_mode_outlined
                    : Icons.dark_mode_outlined,
                color: subtleText,
                size: 19,
              ),
              tooltip: isDark ? 'ብርሃን ገጽታ' : 'ጨለማ ገጽታ',
              onPressed: () => themeProvider.toggleTheme(),
            ),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: RefreshIndicator(
            onRefresh: _refreshAllData,
            color: primaryColor,
            backgroundColor: surfaceColor,
            child: NestedScrollView(
              headerSliverBuilder: (context, innerBoxIsScrolled) {
                return [
                  // 1. The Header (Avatar, Name) - Scrolled freely
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _buildHeader(
                        l10n,
                        profile,
                        userProvider.avatarUrl,
                        primaryColor,
                        onPrimaryColor,
                        surfaceColor,
                        textColor,
                        subtleText,
                        isDark,
                      ),
                    ),
                  ),
                  // 2. The Pins (TabBar) - Correctly Pinned
                  SliverAppBar(
                    backgroundColor: bgColor,
                    surfaceTintColor: Colors.transparent,
                    automaticallyImplyLeading: false,
                    pinned: true,
                    primary: false,
                    toolbarHeight: 0,
                    bottom: PreferredSize(
                      preferredSize: const Size.fromHeight(64),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        decoration: BoxDecoration(
                          color: bgColor,
                          border: Border(
                            bottom: BorderSide(color: borderColor, width: 1),
                          ),
                        ),
                        width: double.infinity,
                        child: TabBar(
                          controller: _tabController,
                          isScrollable: false,
                          tabAlignment: TabAlignment.fill,
                          labelPadding:
                              const EdgeInsets.symmetric(horizontal: 4),
                          dividerColor: Colors.transparent,
                          labelColor: primaryColor,
                          unselectedLabelColor: subtleText,
                          indicatorColor: primaryColor,
                          indicatorWeight: 2.5,
                          indicatorSize: TabBarIndicatorSize.tab,
                          labelStyle: GoogleFonts.notoSansEthiopic(
                            fontWeight: FontWeight.w700,
                            fontSize: 11.5,
                          ),
                          unselectedLabelStyle: GoogleFonts.notoSansEthiopic(
                            fontWeight: FontWeight.w500,
                            fontSize: 11.5,
                          ),
                          tabs: [
                            Tab(
                              height: 60,
                              iconMargin: const EdgeInsets.only(bottom: 4),
                              icon: const Icon(
                                Icons.bar_chart_rounded,
                                size: 18,
                              ),
                              child: Text(
                                l10n.profileTabStatus,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            Tab(
                              height: 60,
                              iconMargin: const EdgeInsets.only(bottom: 4),
                              icon: const Icon(
                                Icons.person_outline_rounded,
                                size: 18,
                              ),
                              child: Text(
                                l10n.profileTabPersonal,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            Tab(
                              height: 60,
                              iconMargin: const EdgeInsets.only(bottom: 4),
                              icon: const Icon(
                                Icons.auto_stories_outlined,
                                size: 18,
                              ),
                              child: Text(
                                l10n.profileTabSpiritual,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            Tab(
                              height: 60,
                              iconMargin: const EdgeInsets.only(bottom: 4),
                              icon: const Icon(
                                Icons.school_outlined,
                                size: 18,
                              ),
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  l10n.profileTabEducation,
                                  maxLines: 1,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ];
              },
              body: TabBarView(
                controller: _tabController,
                children: [
                  _buildStatusTab(l10n, profile, primaryColor, surfaceColor,
                      textColor, subtleText, isDark),
                  _buildPersonalTab(l10n, profile, profileConfig, primaryColor,
                      surfaceColor, textColor, subtleText, isDark),
                  _buildSpiritualTab(l10n, profile, profileConfig, primaryColor,
                      surfaceColor, textColor, subtleText, isDark),
                  _buildEducationTab(l10n, profile, profileConfig, primaryColor,
                      surfaceColor, textColor, subtleText, isDark),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(
      AppLocalizations l10n,
      Map<String, dynamic> profile,
      String? avatarUrl,
      Color primaryColor,
      Color onPrimaryColor,
      Color surfaceColor,
      Color textColor,
      Color subtleText,
      bool isDark) {
    final gold = isDark ? AppColors.accentDark : AppColors.accentColor;
    final fullName = (profile['full_name']?.toString().trim() ?? '');
    final initial =
        fullName.isNotEmpty ? fullName.characters.first.toUpperCase() : 'አ';
    final primarySoft =
        isDark ? AppColors.darkPrimarySoft : AppColors.primarySoft;

    final hasAvatar = avatarUrl != null && avatarUrl.trim().isNotEmpty;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
      child: Column(
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              // Outer Ring
              Container(
                width: 108,
                height: 108,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: gold.withValues(alpha: 0.65),
                    width: 1.5,
                  ),
                ),
              ),
              // Avatar
              CircleAvatar(
                radius: 47,
                backgroundColor: surfaceColor,
                backgroundImage: hasAvatar
                    ? CachedNetworkImageProvider(avatarUrl)
                    : null,
                child: !hasAvatar
                    ? Text(
                        initial,
                        style: GoogleFonts.notoSerifEthiopic(
                          fontSize: 34,
                          fontWeight: FontWeight.w700,
                          color: primaryColor,
                        ),
                      )
                    : null,
              ),
              // Camera Button
              Positioned(
                bottom: 2,
                right: 2,
                child: GestureDetector(
                  onTap: _pickAndUploadImage,
                  child: Container(
                    padding: const EdgeInsets.all(7),
                    decoration: BoxDecoration(
                      color: primaryColor,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isDark
                            ? AppColors.darkBackground
                            : AppColors.backgroundColor,
                        width: 2,
                      ),
                    ),
                    child: Icon(
                      Icons.photo_camera_rounded,
                      color: onPrimaryColor,
                      size: 15,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            fullName.isNotEmpty ? fullName : l10n.profileNoName,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.notoSerifEthiopic(
              color: textColor,
              fontSize: 21,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          if ((profile['member_id']?.toString() ?? '').isNotEmpty)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 5),
              decoration: BoxDecoration(
                color: primarySoft,
                borderRadius: BorderRadius.circular(99),
                border: Border.all(
                  color: primaryColor.withValues(alpha: 0.25),
                ),
              ),
              child: Text(
                profile['member_id'].toString(),
                style: TextStyle(
                  fontFamily: 'monospace',
                  color: primaryColor,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.6,
                ),
              ),
            )
          else
            Text(
              profile['email']?.toString() ?? '',
              style: GoogleFonts.notoSansEthiopic(
                color: subtleText,
                fontSize: 13,
              ),
            ),
        ],
      ),
    );
  }

  // --- TAB CONTENT ---

  Widget _buildStatusTab(
      AppLocalizations l10n,
      Map<String, dynamic> profile,
      Color primaryColor,
      Color surfaceColor,
      Color textColor,
      Color subtleText,
      bool isDark) {
    final status =
        profile['service_status']?.toString().toLowerCase() ?? 'inactive';
    final isActive = status == 'active';
    final isOnBreak = status == 'onbreak';
    final borderColor = isDark ? AppColors.darkBorder : AppColors.borderColor;
    final successColor = isDark ? AppColors.successDark : AppColors.successLight;
    final warningColor = isDark ? AppColors.warningDark : AppColors.warningLight;
    final dangerColor = isDark ? AppColors.dangerDark : AppColors.dangerLight;
    final goldColor = isDark ? AppColors.accentDark : AppColors.accentColor;

    return ListView(
      primary: false,
      key: const PageStorageKey('status_tab'),
      padding: const EdgeInsets.all(16),
      children: [
        // Status Card
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: surfaceColor,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: borderColor),
          ),
          child: Column(
            children: [
              Text(
                l10n.profileServiceStatus,
                style: GoogleFonts.notoSansEthiopic(
                  color: textColor,
                  fontSize: 15.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 18),
              if (isActive)
                Icon(Icons.check_circle_rounded, color: successColor, size: 42)
              else if (isOnBreak)
                Icon(Icons.pause_circle_rounded, color: warningColor, size: 42)
              else
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: dangerColor, width: 2),
                  ),
                  child: Icon(Icons.close_rounded, color: dangerColor, size: 28),
                ),
              const SizedBox(height: 14),
              Text(
                isActive
                    ? (profile['service_sector']?.toString() ??
                        l10n.profileStatusActive)
                    : (isOnBreak
                        ? l10n.profileStatusOnBreak
                        : l10n.profileStatusInactive),
                textAlign: TextAlign.center,
                style: GoogleFonts.notoSansEthiopic(
                  color: isActive
                      ? successColor
                      : (isOnBreak ? warningColor : dangerColor),
                  fontSize: 17.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                l10n.profileStatusManagedByAdmin,
                textAlign: TextAlign.center,
                style: GoogleFonts.notoSansEthiopic(
                  color: subtleText,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // Attendance Card
        FutureBuilder<dynamic>(
          future: _attendanceFuture,
          builder: (context, snapshot) {
            int present = 0;
            int absent = 0;
            double percent = 0;
            if (snapshot.hasData &&
                snapshot.data is Map &&
                snapshot.data['success'] == true) {
              final l = snapshot.data['data'];
              if (l is List) {
                present = l
                    .where((i) =>
                        i['status']?.toString().toLowerCase() == 'present')
                    .length;
                absent = l
                    .where((i) =>
                        i['status']?.toString().toLowerCase() == 'absent')
                    .length;
                if (l.isNotEmpty) percent = present / l.length;
              }
            }

            return GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const UserAttendanceHistoryScreen(),
                  ),
                );
              },
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: surfaceColor,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: borderColor),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            l10n.profileAttendanceSummary,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.notoSansEthiopic(
                              color: textColor,
                              fontWeight: FontWeight.w700,
                              fontSize: 15.5,
                            ),
                          ),
                        ),
                        Icon(
                          Icons.chevron_right_rounded,
                          color: subtleText,
                          size: 20,
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircularPercentIndicator(
                          radius: 44,
                          lineWidth: 7.5,
                          percent: percent.clamp(0.0, 1.0),
                          center: Text(
                            '${(percent * 100).toInt()}%',
                            style: TextStyle(
                              color: textColor,
                              fontWeight: FontWeight.w700,
                              fontSize: 15,
                            ),
                          ),
                          progressColor: primaryColor,
                          backgroundColor: isDark
                              ? AppColors.darkSurface2
                              : AppColors.surfaceMuted,
                          circularStrokeCap: CircularStrokeCap.round,
                        ),
                        const SizedBox(width: 22),
                        Flexible(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _legendRow(
                                Icons.check_circle_outline_rounded,
                                '${l10n.profilePresent}: $present',
                                successColor,
                                subtleText,
                              ),
                              const SizedBox(height: 10),
                              _legendRow(
                                Icons.cancel_outlined,
                                '${l10n.profileAbsent}: $absent',
                                dangerColor,
                                subtleText,
                              ),
                              const SizedBox(height: 10),
                              _legendRow(
                                Icons.event_note_rounded,
                                '${l10n.profileOnLeave}: 0',
                                goldColor,
                                subtleText,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Text(
                      l10n.profileClickToSeeHistory,
                      style: GoogleFonts.notoSansEthiopic(
                        color: primaryColor,
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 14),
        _buildReadingHistoryCard(
          l10n,
          primaryColor,
          surfaceColor,
          textColor,
          subtleText,
          isDark,
        ),
        const SizedBox(height: 80),
      ],
    );
  }

  Widget _legendRow(IconData icon, String text, Color color, Color textColor) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: color, size: 17),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.notoSansEthiopic(color: textColor, fontSize: 13),
          ),
        ),
      ],
    );
  }

  // --- LIST TABS ---

  Widget _buildPersonalTab(
      AppLocalizations l10n,
      Map<String, dynamic> profile,
      ProfileConfigProvider profileConfig,
      Color primaryColor,
      Color surfaceColor,
      Color textColor,
      Color subtleText,
      bool isDark) {
    // Build list of rows dynamically
    final List<Widget> rows = [];

    // Standard fields (aligned with complete 21-field registration ledger)
    final standardFields = [
      {
        'icon': Icons.badge_outlined,
        'label': 'የአባል መለያ ቁጥር',
        'key': 'member_id'
      },
      {'icon': Icons.workspace_premium_outlined, 'label': 'ማዕረግ', 'key': 'title_maereg'},
      {
        'icon': Icons.favorite_outline_rounded,
        'label': l10n.profileChristianName,
        'key': 'christian_name'
      },
      {'icon': Icons.wc_rounded, 'label': l10n.profileGender, 'key': 'gender'},
      {
        'icon': Icons.cake_outlined,
        'label': l10n.profileDob,
        'key': 'dob'
      },
      {'icon': Icons.public_rounded, 'label': 'ዜግነት', 'key': 'nationality'},
      {
        'icon': Icons.phone_outlined,
        'label': 'ዋና ስልክ ቁጥር',
        'key': 'phone_number'
      },
      {
        'icon': Icons.add_call,
        'label': 'ሁለተኛ ስልክ ቁጥር',
        'key': 'phone_number_2'
      },
      {
        'icon': Icons.location_city_rounded,
        'label': 'የመኖሪያ ከተማ',
        'key': 'address_ketema'
      },
      {
        'icon': Icons.map_outlined,
        'label': 'የመኖሪያ ሰፈር',
        'key': 'address_sefer'
      },
      {
        'icon': Icons.home_outlined,
        'label': 'የቤት ቁጥር',
        'key': 'address_yebet_kutir'
      },
      {
        'icon': Icons.send_outlined,
        'label': 'ቴሌግራም ዩዘርኔም',
        'key': 'telegram_username'
      },
      {
        'icon': Icons.health_and_safety_outlined,
        'label': 'የአደጋ ጊዜ ተጠሪ (ስም)',
        'key': 'emergency_contact_name'
      },
      {
        'icon': Icons.phone_forwarded_outlined,
        'label': 'የአደጋ ጊዜ ተጠሪ (ስልክ)',
        'key': 'emergency_contact_phone'
      },
      {
        'icon': Icons.groups_outlined,
        'label': 'የአደጋ ጊዜ ተጠሪ (ዝምድና)',
        'key': 'emergency_contact_relation'
      },
      {
        'icon': Icons.person_outline_rounded,
        'label': l10n.profileMotherName,
        'key': 'mother_name'
      },
      {'icon': Icons.calendar_month_outlined, 'label': l10n.profileAge, 'key': 'age'},
    ];

    for (var field in standardFields) {
      if (rows.isNotEmpty) rows.add(_buildDivider());
      dynamic val = profile[field['key']];

      // Special handling for Birthday (DOB)
      if (field['key'] == 'dob' && val != null) {
        val = _formatBirthday(val.toString());
      }

      rows.add(_buildDetailRow(field['icon'] as IconData,
          field['label'] as String, val, primaryColor, subtleText, textColor));
    }

    // Add custom fields from config
    final personalFields = profileConfig.customFields
        .where((f) =>
            f is Map &&
            f['profile_tab']?.toString().toUpperCase() == 'PERSONAL')
        .toList();

    for (var field in personalFields) {
      if (rows.isNotEmpty) rows.add(_buildDivider());
      final fieldMap = field as Map<String, dynamic>;
      final val = _getCustomFieldValue(profile, fieldMap);
      rows.add(_buildDetailRow(
          Icons.info_outline,
          fieldMap['name']?.toString() ?? l10n.profileCustomFieldDefault,
          val,
          primaryColor,
          subtleText,
          textColor));
    }

    return ListView(
      primary: false, // Fix ScrollController conflict
      key: const PageStorageKey('personal_tab'),
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          decoration: BoxDecoration(
            color: surfaceColor,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isDark ? AppColors.darkBorder : AppColors.borderColor,
            ),
          ),
          child: Column(children: rows),
        ),
        const SizedBox(height: 80),
      ],
    );
  }

  Widget _buildSpiritualTab(
      AppLocalizations l10n,
      Map<String, dynamic> profile,
      ProfileConfigProvider profileConfig,
      Color primaryColor,
      Color surfaceColor,
      Color textColor,
      Color subtleText,
      bool isDark) {
    List<Widget> rows = [];

    rows.add(_buildDetailRow(Icons.verified_user_outlined, 'የአባልነት አይነት',
        profile['membership_type'], primaryColor, subtleText, textColor));
    rows.add(_buildDivider());

    rows.add(_buildDetailRow(
        Icons.groups_outlined, 'ትውልድ', profile['tiwlid'], primaryColor, subtleText, textColor));
    rows.add(_buildDivider());

    if (profileConfig.isWidgetVisible('confession_father_name')) {
      rows.add(_buildDetailRow(
          Icons.person_pin_outlined,
          l10n.profileConfessionFather,
          profile['confession_father_name'],
          primaryColor,
          subtleText,
          textColor));
      rows.add(_buildDivider());
      rows.add(_buildDetailRow(
          Icons.phone_in_talk_outlined,
          'የንስሐ አባት ስልክ',
          profile['confession_father_phone'],
          primaryColor,
          subtleText,
          textColor));
      rows.add(_buildDivider());
      rows.add(_buildDetailRow(
          Icons.church_outlined,
          'የንስሐ አባት ደብር',
          profile['confession_father_debir'],
          primaryColor,
          subtleText,
          textColor));
      rows.add(_buildDivider());
    }

    rows.add(_buildDetailRow(
        Icons.auto_stories_outlined,
        'መንፈሳዊ ትምህርት ደረጃ',
        profile['spiritual_education_level'],
        primaryColor,
        subtleText,
        textColor));
    rows.add(_buildDivider());

    rows.add(_buildDetailRow(
        Icons.school_outlined,
        'ዓለማዊ ትምህርት ደረጃ',
        profile['academic_level'],
        primaryColor,
        subtleText,
        textColor));
    rows.add(_buildDivider());

    rows.add(_buildDetailRow(
        Icons.menu_book_rounded,
        'የአብነት ትምህርት',
        profile['abinet_education'],
        primaryColor,
        subtleText,
        textColor));
    rows.add(_buildDivider());

    rows.add(_buildDetailRow(
        Icons.calendar_today_rounded,
        'ሰ.ት.ቤት የጀመሩበት ጊዜ',
        profile['sunday_school_start_year'],
        primaryColor,
        subtleText,
        textColor));
    rows.add(_buildDivider());

    if (profileConfig.isWidgetVisible('spiritual_class')) {
      rows.add(_buildDetailRow(Icons.class_outlined, l10n.profileSpiritualClass,
          profile['spiritual_class'], primaryColor, subtleText, textColor));
    }

    if (profileConfig.isWidgetVisible('kifil')) {
      if (rows.isNotEmpty) rows.add(_buildDivider());
      rows.add(_buildDetailRow(Icons.grid_view_rounded, 'የሚያገለግሉበት ክፍል',
          profile['kifil'], primaryColor, subtleText, textColor));
    }

    rows.add(_buildDivider());
    rows.add(_buildDetailRow(Icons.account_tree_outlined, 'ንዑስ የሆኑበት ክፍል',
        profile['sub_department'], primaryColor, subtleText, textColor));
    rows.add(_buildDivider());
    rows.add(_buildDetailRow(
        Icons.star_outline_rounded,
        'ሊያገለግሉበት የሚፈልጉት ክፍል',
        profile['desired_service_department'],
        primaryColor,
        subtleText,
        textColor));
    rows.add(_buildDivider());
    rows.add(_buildDetailRow(Icons.auto_awesome_outlined, 'ተሰጥኦ', profile['talent'],
        primaryColor, subtleText, textColor));
    rows.add(_buildDivider());
    rows.add(_buildDetailRow(Icons.flag_outlined, 'የወደፊት አላማ', profile['future_goal'],
        primaryColor, subtleText, textColor));

    // Add custom fields from config
    final spiritualFields = profileConfig.customFields
        .where((f) =>
            f is Map &&
            f['profile_tab']?.toString().toUpperCase() == 'SPIRITUAL')
        .toList();
    for (var field in spiritualFields) {
      if (rows.isNotEmpty) rows.add(_buildDivider());
      final fieldMap = field as Map<String, dynamic>;
      final val = _getCustomFieldValue(profile, fieldMap);
      rows.add(_buildDetailRow(
          Icons.info_outline,
          fieldMap['name']?.toString() ?? l10n.profileCustomFieldDefault,
          val,
          primaryColor,
          subtleText,
          textColor));
    }

    return ListView(
      primary: false, // Fix ScrollController conflict
      key: const PageStorageKey('spiritual_tab'),
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          decoration: BoxDecoration(
            color: surfaceColor,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isDark ? AppColors.darkBorder : AppColors.borderColor,
            ),
          ),
          child: Column(children: rows),
        ),
        const SizedBox(height: 80),
      ],
    );
  }

  String? _getCustomFieldValue(
      Map<String, dynamic> profile, Map<String, dynamic> fieldMap) {
    final name = fieldMap['name']?.toString();
    if (name == null) return null;

    final fieldType = (fieldMap['field_type'] ?? fieldMap['type'])
            ?.toString()
            .toUpperCase() ??
        'TEXT';
    final options = fieldMap['options'] as List<dynamic>? ?? [];

    String? rawValue;

    // 1. Try direct lookup
    if (profile.containsKey(name) && profile[name] != null) {
      rawValue = profile[name]?.toString();
    }
    // 2. Try fallback lookup
    else if (profile['custom_fields_detail'] is List) {
      final details = profile['custom_fields_detail'] as List;
      final match = details.firstWhere(
          (d) => d is Map && d['field_name'] == name,
          orElse: () => null);
      if (match != null) {
        rawValue = match['field_value']?.toString();
      }
    }

    if (rawValue == null) return null;

    // If it's an option-based type, try to find the label
    final isChoiceBased = [
      'DROPDOWN',
      'RADIO',
      'CHECKBOX',
      'MULTISELECT',
      'VOTE',
      'TOGGLE'
    ].contains(fieldType);

    if (isChoiceBased && options.isNotEmpty) {
      final matches = options.where((opt) => opt['id'].toString() == rawValue);
      final match = matches.isNotEmpty ? matches.first : null;
      if (match != null) {
        return match['option_value']?.toString();
      }
    }

    return rawValue;
  }

  // State for filtering
  String? _selectedSpiritualClass;
  int? _selectedYear;
  bool _initialFilterSet = false;

  final List<String> _spiritualClasses = [
    '1ኛ ክፍል',
    '2ኛ ክፍል',
    '3ኛ ክፍል',
    '4ኛ ክፍል',
    '5ኛ ክፍል',
    '6ኛ ክፍል',
    '7ኛ ክፍል',
    '8ኛ ክፍል',
    '9ኛ ክፍል',
    '10ኛ ክፍል',
    '11ኛ ክፍል',
    '12ኛ ክፍል'
  ];

  List<int> _getYearOptions() {
    // Current Ethiopian Year approximation (based on logs seeing 2018)
    final current = 2018;
    return List.generate(10, (i) => current - i);
  }

  void _updateGradesFilter() {
    setState(() {
      _gradesFuture = GradeService.getMyGrades(
          spiritualClassOverride: _selectedSpiritualClass,
          yearOverride: _selectedYear);
    });
  }

  Widget _buildEducationTab(
      AppLocalizations l10n,
      Map<String, dynamic> profile,
      ProfileConfigProvider config,
      Color primaryColor,
      Color surfaceColor,
      Color textColor,
      Color subtleText,
      bool isDark) {
    // Initialize filters once from profile data
    if (!_initialFilterSet) {
      if (profile['spiritual_class'] != null) {
        _selectedSpiritualClass = profile['spiritual_class'];
      }
      _selectedYear = 2018; // Default
      _initialFilterSet = true;
    }

    return ListView(
      primary: false, // Fix ScrollController conflict
      key: const PageStorageKey('education_tab'),
      padding: const EdgeInsets.all(16),
      children: [
        // Filter Section
        Container(
          margin: const EdgeInsets.only(bottom: 16),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
              color: surfaceColor,
              borderRadius: BorderRadius.circular(12),
              border:
                  Border.all(color: isDark ? Colors.white10 : Colors.black12)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("ማጣሪያ (Filter)",
                  style: GoogleFonts.notoSansEthiopic(
                      color: primaryColor,
                      fontSize: 12,
                      fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: DropdownButtonFormField<String>(
                      initialValue:
                          _spiritualClasses.contains(_selectedSpiritualClass)
                              ? _selectedSpiritualClass
                              : null,
                      dropdownColor: surfaceColor,
                      style: GoogleFonts.notoSansEthiopic(
                          color: textColor, fontSize: 13),
                      decoration: InputDecoration(
                        labelText: l10n.profileFilterClassLabel,
                        labelStyle: TextStyle(color: subtleText, fontSize: 12),
                        contentPadding:
                            EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8)),
                        enabledBorder: OutlineInputBorder(
                            borderSide: BorderSide(
                                color:
                                    isDark ? Colors.white24 : Colors.black12),
                            borderRadius: BorderRadius.circular(8)),
                      ),
                      items: _spiritualClasses
                          .map(
                              (c) => DropdownMenuItem(value: c, child: Text(c)))
                          .toList(),
                      onChanged: (val) {
                        _selectedSpiritualClass = val;
                        _updateGradesFilter();
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: DropdownButtonFormField<int>(
                      initialValue: _selectedYear,
                      dropdownColor: surfaceColor,
                      style: GoogleFonts.notoSansEthiopic(
                          color: textColor, fontSize: 13),
                      decoration: InputDecoration(
                        labelText: l10n.profileFilterYear,
                        labelStyle: TextStyle(color: subtleText, fontSize: 12),
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 8),
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8)),
                        enabledBorder: OutlineInputBorder(
                            borderSide: BorderSide(
                                color:
                                    isDark ? Colors.white24 : Colors.black12),
                            borderRadius: BorderRadius.circular(8)),
                      ),
                      items: _getYearOptions()
                          .map((y) => DropdownMenuItem(
                              value: y, child: Text(y.toString())))
                          .toList(),
                      onChanged: (val) {
                        _selectedYear = val;
                        _updateGradesFilter();
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        FutureBuilder<dynamic>(
          future: _gradesFuture,
          builder: (context, snapshot) {
            // Handle Loading
            if (snapshot.connectionState == ConnectionState.waiting) {
              return Center(
                  child: CircularProgressIndicator(color: primaryColor));
            }

            List<Map<String, dynamic>> courses = [];
            bool hasError = false;

            if (snapshot.hasData) {
              final data = snapshot.data;
              if (data['success'] == false) {
                hasError = true;
              } else {
                try {
                  final d = data['data'];
                  if (d is Map) {
                    d.forEach((k, v) {
                      if (v is List) {
                        courses.addAll(List<Map<String, dynamic>>.from(v));
                      }
                    });
                  } else if (d is List) {
                    courses = List<Map<String, dynamic>>.from(d);
                  }
                } catch (e) {
                  developer.log("Error parsing grades: $e",
                      name: 'ProfileScreen', error: e);
                }
              }
            }

            if (courses.isNotEmpty) {
              developer.log(
                  "DEBUG ProfileScreen: First Course Structure: ${courses[0]}",
                  name: 'ProfileScreen');
            }

            if (courses.isEmpty) {
              return Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: surfaceColor,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color:
                        isDark ? AppColors.darkBorder : AppColors.borderColor,
                  ),
                ),
                child: Column(
                  children: [
                    Icon(Icons.menu_book_rounded, size: 38, color: subtleText),
                    const SizedBox(height: 10),
                    Text(
                      hasError
                          ? l10n.profileNoGradesFound
                          : l10n.profileNoGradesYet,
                      style: GoogleFonts.notoSansEthiopic(color: subtleText),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              );
            }

            return Container(
              decoration: BoxDecoration(
                  color: surfaceColor,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.white10)),
              child: Column(
                children: [
                  Padding(
                      padding: const EdgeInsets.all(16),
                      child: Align(
                          alignment: Alignment.centerLeft,
                          child: Text(l10n.profileGradeList,
                              style: GoogleFonts.notoSansEthiopic(
                                  color: primaryColor,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16)))),
                  ...courses.map((c) => _buildCourseItem(
                      l10n, c, primaryColor, textColor, subtleText, isDark))
                ],
              ),
            );
          },
        ),
        const SizedBox(height: 20),
        Container(
          decoration: BoxDecoration(
            color: surfaceColor,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isDark ? AppColors.darkBorder : AppColors.borderColor,
            ),
          ),
          child: Column(
            children: [
              _buildDetailRow(
                  Icons.school_outlined,
                  l10n.profileAcademicLevel,
                  profile['academic_level'],
                  primaryColor,
                  subtleText,
                  textColor),
              _buildDivider(),
              _buildDetailRow(Icons.person_outline_rounded, l10n.profileParentName,
                  profile['parent_name'], primaryColor, subtleText, textColor),
              _buildDivider(),
              _buildDetailRow(
                  Icons.phone_outlined,
                  l10n.profileParentPhone,
                  profile['parent_phone_number'],
                  primaryColor,
                  subtleText,
                  textColor),
            ],
          ),
        ),
        const SizedBox(height: 20),

        // Custom Fields for Education and Family
        _buildCategorizedCustomFieldsSection(
            l10n,
            profile,
            config,
            ['EDUCATION', 'FAMILY'],
            primaryColor,
            surfaceColor,
            textColor,
            subtleText,
            isDark),

        const SizedBox(height: 80),
      ],
    );
  }

  Widget _buildCategorizedCustomFieldsSection(
      AppLocalizations l10n,
      Map<String, dynamic> profile,
      ProfileConfigProvider config,
      List<String> tabs,
      Color primaryColor,
      Color surfaceColor,
      Color textColor,
      Color subtleText,
      bool isDark) {
    final fields = config.customFields
        .where((f) =>
            f is Map &&
            tabs.contains(f['profile_tab']?.toString().toUpperCase()))
        .toList();

    if (fields.isEmpty) return const SizedBox.shrink();

    List<Widget> rows = [];
    for (var field in fields) {
      if (rows.isNotEmpty) rows.add(_buildDivider());
      final fieldMap = field as Map<String, dynamic>;
      final val = _getCustomFieldValue(profile, fieldMap);
      rows.add(_buildDetailRow(
          Icons.info_outline,
          fieldMap['name']?.toString() ?? l10n.profileCustomFieldDefault,
          val,
          primaryColor,
          subtleText,
          textColor));
    }

    return Container(
      decoration: BoxDecoration(
          color: surfaceColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: isDark ? Colors.white10 : Colors.black12)),
      child: Column(children: rows),
    );
  }

  Widget _buildCourseItem(AppLocalizations l10n, Map<String, dynamic> c,
      Color primaryColor, Color textColor, Color subtleText, bool isDark) {
    double score = 0;
    try {
      if (c['total'] != null) {
        score = double.parse(c['total'].toString());
      } else if (c['score'] != null) {
        score = double.parse(c['score'].toString());
      }
    } catch (e) {
      developer.log("Error parsing course score: $e",
          name: 'ProfileScreen', error: e);
    }

    // Backend returns 'scores' list for assessments, but we support 'assessments' too just in case
    final assessments = (c['scores'] ?? c['assessments']) is List
        ? (c['scores'] ?? c['assessments']) as List
        : [];

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
          color: isDark
              ? Colors.white.withValues(alpha: 0.03)
              : Colors.black.withValues(alpha: 0.03),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: isDark ? Colors.white10 : Colors.black12)),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          key: PageStorageKey('course_${c['course_id'] ?? c['course_name']}'),
          initiallyExpanded: false,
          iconColor: primaryColor,
          collapsedIconColor: subtleText,
          tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          leading: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
                color: primaryColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8)),
            child: Icon(Icons.menu_book_rounded, color: primaryColor, size: 20),
          ),
          title: Text(
            c['course_name']?.toString() ?? '-',
            style: GoogleFonts.notoSansEthiopic(
                color: textColor, fontSize: 15, fontWeight: FontWeight.w600),
          ),
          subtitle: assessments.isEmpty
              ? Text(l10n.profileNoGradesYet,
                  style: TextStyle(color: subtleText, fontSize: 11))
              : Text(l10n.profileAssessmentsCount(assessments.length),
                  style: TextStyle(color: subtleText, fontSize: 11)),
          children: [
            if (assessments.isEmpty)
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(l10n.profileNoAssessments,
                    style: TextStyle(
                        color: subtleText, fontStyle: FontStyle.italic)),
              )
            else ...[
              Container(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    // Header
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(l10n.profileAssessmentType,
                            style: TextStyle(
                                color: subtleText,
                                fontSize: 11,
                                fontWeight: FontWeight.bold)),
                        Text(l10n.profileScore,
                            style: TextStyle(
                                color: subtleText,
                                fontSize: 11,
                                fontWeight: FontWeight.bold)),
                      ],
                    ),
                    Divider(
                        color: isDark ? Colors.white12 : Colors.black12,
                        height: 20),
                    // List
                    ...assessments.map((a) {
                      final aName = a['assessment_name'] ?? a['name'] ?? '-';
                      final aScore = a['score'] ?? 0;
                      final aMax = a['max_score'] ?? a['total'] ?? 100;

                      // Decide how to show score
                      final scoreText =
                          (a['max_score'] != null || a['total'] != null)
                              ? "$aScore / $aMax"
                              : "$aScore";

                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(aName,
                                  style: GoogleFonts.notoSansEthiopic(
                                      color: textColor.withValues(alpha: 0.9),
                                      fontSize: 13)),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 2),
                              decoration: BoxDecoration(
                                  color: isDark
                                      ? Colors.white.withValues(alpha: 0.05)
                                      : Colors.black.withValues(alpha: 0.05),
                                  borderRadius: BorderRadius.circular(4)),
                              child: Text(scoreText,
                                  style: TextStyle(
                                      color: primaryColor,
                                      fontSize: 13,
                                      fontFamily: 'Courier')),
                            ),
                          ],
                        ),
                      );
                    }),
                    const Divider(color: Colors.white24, height: 32),
                    // Summary Footer
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(l10n.profileTotalScoreLabel,
                                style: GoogleFonts.poppins(
                                    color: subtleText, fontSize: 10)),
                          ],
                        ),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          children: [
                            Text(
                              score.toStringAsFixed(1),
                              style: GoogleFonts.poppins(
                                  color: primaryColor,
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold),
                            ),
                            Text("%",
                                style: GoogleFonts.poppins(
                                    color: primaryColor.withValues(alpha: 0.7),
                                    fontSize: 14)),
                          ],
                        )
                      ],
                    )
                  ],
                ),
              )
            ]
          ],
        ),
      ),
    );
  }

  // --- HELPERS ---

  Widget _buildDetailRow(IconData icon, String label, dynamic value,
      Color primaryColor, Color subtleText, Color textColor,
      {bool isGold = false}) {
    final displayValue = (value == null || value.toString().trim().isEmpty)
        ? '—'
        : value.toString();
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(9),
              color: primaryColor.withValues(alpha: 0.08),
              border: Border.all(color: primaryColor.withValues(alpha: 0.2)),
            ),
            child: Icon(icon, color: primaryColor, size: 18),
          ),
          const SizedBox(width: 14),
          Expanded(
            flex: 5,
            child: Text(
              label,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.notoSansEthiopic(
                color: subtleText,
                fontSize: 12.5,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Flexible(
            flex: 5,
            child: Text(
              displayValue,
              textAlign: TextAlign.end,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.notoSansEthiopic(
                color: isGold ? primaryColor : textColor,
                fontWeight: FontWeight.w700,
                fontSize: 13.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDivider() {
    final isDark = context.read<ThemeProvider>().isDarkMode(context);
    return Divider(
      height: 1,
      thickness: 1,
      color: isDark ? AppColors.darkBorder : AppColors.borderColor,
      indent: 16,
      endIndent: 16,
    );
  }

  Widget _buildReadingHistoryCard(
    AppLocalizations l10n,
    Color primaryColor,
    Color surfaceColor,
    Color textColor,
    Color subtleText,
    bool isDark,
  ) {
    final borderColor = isDark ? AppColors.darkBorder : AppColors.borderColor;
    final onPrimary = isDark ? AppColors.darkOnPrimary : AppColors.onPrimary;
    final mutedTrack = isDark ? AppColors.darkSurface2 : AppColors.surfaceMuted;

    return FutureBuilder<dynamic>(
      future: _booksFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return SizedBox(
            height: 100,
            child: Center(
              child: CircularProgressIndicator(color: primaryColor),
            ),
          );
        }

        final data = snapshot.data;
        List<dynamic> allBooks = [];
        if (data is Map && data['success'] == true) {
          allBooks = data['data'] ?? [];
        } else if (data is List) {
          allBooks = data;
        }

        final toRead = allBooks.where((b) {
          final r = b['is_read'];
          return r != true && r != 1 && r != '1';
        }).toList();
        final read = allBooks.where((b) {
          final r = b['is_read'];
          return r == true || r == 1 || r == '1';
        }).toList();

        final currentList = _readingTab == 0 ? toRead : read;

        return Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: surfaceColor,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: borderColor),
          ),
          child: Column(
            children: [
              // Responsive Header & Tabs
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 10,
                runSpacing: 10,
                children: [
                  Text(
                    l10n.profileLibrary,
                    style: GoogleFonts.notoSansEthiopic(
                      color: textColor,
                      fontWeight: FontWeight.w700,
                      fontSize: 15.5,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      color: mutedTrack,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _buildTabButton(
                          l10n.profileToRead,
                          0,
                          toRead.length,
                          primaryColor,
                          onPrimary,
                          subtleText,
                        ),
                        _buildTabButton(
                          l10n.profileRead,
                          1,
                          read.length,
                          primaryColor,
                          onPrimary,
                          subtleText,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              if (currentList.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  child: Text(
                    _readingTab == 0
                        ? l10n.profileNoBooksToRead
                        : l10n.profileNoBooksRead,
                    style: GoogleFonts.notoSansEthiopic(color: subtleText),
                  ),
                )
              else
                ...currentList.map((book) {
                  final title = book['title'] ??
                      book['bookTitle'] ??
                      l10n.profileUnknownTitle;
                  final deadlineRaw = book['deadline'] ?? book['finishBy'];
                  final id = book['id']?.toString() ??
                      book['assignedBookId']?.toString();
                  String deadlineStr = "";

                  if (deadlineRaw != null) {
                    try {
                      final dt = DateTime.parse(deadlineRaw.toString());
                      final now = DateTime.now();
                      final diff = dt.difference(now).inDays;
                      final etDate = EthiopianDate.fromGregorian(dt);
                      deadlineStr =
                          "$etDate (${diff > 0 ? l10n.profileDaysRemaining(diff) : l10n.profileTimeElapsed})";
                    } catch (e) {
                      deadlineStr = deadlineRaw.toString();
                    }
                  }

                  return Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Row(
                          children: [
                            Transform.scale(
                              scale: 1.2,
                              child: Checkbox(
                                value: _readingTab ==
                                    1, // Checked if in 'Read' tab
                                activeColor: Colors.green,
                                side: BorderSide(color: primaryColor, width: 2),
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(4)),
                                onChanged: (val) async {
                                  if (id == null) return;
                                  // Optimistic toggle? Or just strict 'mark as read'
                                  // If in "To Read" (0), val becomes true -> Move to Read
                                  // If in "Read" (1), val becomes false -> Move back to To Read
                                  bool newStatus = val == true;
                                  if (_readingTab == 1 && val == false) {
                                    newStatus = false;
                                  } else if (_readingTab == 0 && val == true) {
                                    newStatus = true;
                                  } else {
                                    return; // No change logic needed
                                  }

                                  // Disable UI or show loader? Simple async update.
                                  await ProfileService.updateBookStatus(
                                      id, newStatus);
                                  if (!mounted) return;
                                  _initializeFutures(); // Refresh data
                                },
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(title,
                                      style: GoogleFonts.notoSansEthiopic(
                                          color: textColor,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 14)),
                                  const SizedBox(height: 4),
                                  if (_readingTab == 0 &&
                                      deadlineStr.isNotEmpty)
                                    Text(
                                        "${l10n.profileDeadlinePrefix} $deadlineStr",
                                        style: GoogleFonts.notoSansEthiopic(
                                            color: primaryColor, fontSize: 12)),
                                  if (_readingTab == 1)
                                    Text(l10n.profileReadConfirmed,
                                        style: GoogleFonts.notoSansEthiopic(
                                            color: Colors.green, fontSize: 12))
                                ],
                              ),
                            )
                          ],
                        ),
                      ),
                      if (book != currentList.last)
                        Divider(
                            color: Colors.white.withValues(alpha: 0.05),
                            height: 1),
                    ],
                  );
                })
            ],
          ),
        );
      },
    );
  }

  Widget _buildTabButton(String text, int index, int count, Color primaryColor,
      Color onPrimary, Color subtleText) {
    final bool isSelected = _readingTab == index;
    return GestureDetector(
      onTap: () => setState(() => _readingTab = index),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? primaryColor : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          '$text ($count)',
          style: GoogleFonts.notoSansEthiopic(
            color: isSelected ? onPrimary : subtleText,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            fontSize: 11.5,
          ),
        ),
      ),
    );
  }

  String _formatBirthday(String dobStr) {
    if (dobStr.isEmpty) return '-';
    try {
      final dt = DateTime.tryParse(dobStr);
      if (dt == null) return dobStr;

      // If it's the \"1899\" default or something clearly invalid, hide it
      if (dt.year < 1920) return '-';

      final etDate = EthiopianDate.fromGregorian(dt);
      return etDate.toString();
    } catch (e) {
      return dobStr;
    }
  }
}
