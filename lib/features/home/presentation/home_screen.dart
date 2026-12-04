import 'package:amde_haymanot_abalat_guday/core/constants/app_colors.dart';
import 'package:amde_haymanot_abalat_guday/core/providers/language_provider.dart';
import 'package:amde_haymanot_abalat_guday/core/providers/theme_provider.dart';
import 'package:amde_haymanot_abalat_guday/core/providers/user_provider.dart';
import 'package:amde_haymanot_abalat_guday/core/widgets/app_drawer.dart';
import 'package:amde_haymanot_abalat_guday/features/activities/presentation/chat_screen.dart';
import 'package:amde_haymanot_abalat_guday/features/home/presentation/homepage.dart';
import 'package:amde_haymanot_abalat_guday/features/learning/presentation/learning_screen.dart';
import 'package:amde_haymanot_abalat_guday/features/profile/presentation/profile_screen.dart';
import 'package:amde_haymanot_abalat_guday/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  /// Opens the app's main navigation drawer from any nested tab screen.
  static void openDrawer(BuildContext context) {
    final state = context.findAncestorStateOfType<_HomeScreenState>();
    state?.openDrawer();
  }

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  void openDrawer() {
    _scaffoldKey.currentState?.openDrawer();
  }

  void _onItemTapped(int index) {
    if (_selectedIndex == index) return;
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final userProvider = context.watch<UserProvider>();
    final languageProvider = context.watch<LanguageProvider>();
    final userId = userProvider.userProfile?['id']?.toString() ?? 'anonymous';

    final List<Widget> pages = [
      UnifiedHomePage(onNavigateTab: _onItemTapped),
      const ChatScreen(),
      const LearningScreen(),
      const ProfileScreen(),
    ];

    return Scaffold(
      body: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth > 700) {
            return _TabletLayout(
              selectedIndex: _selectedIndex,
              onItemTapped: _onItemTapped,
              pages: pages,
              userId: userId,
              languageProvider: languageProvider,
              scaffoldKey: _scaffoldKey,
            );
          } else {
            return _MobileLayout(
              selectedIndex: _selectedIndex,
              onItemTapped: _onItemTapped,
              pages: pages,
              userId: userId,
              languageProvider: languageProvider,
              scaffoldKey: _scaffoldKey,
            );
          }
        },
      ),
    );
  }
}

class _MobileLayout extends StatelessWidget {
  final int selectedIndex;
  final Function(int) onItemTapped;
  final List<Widget> pages;
  final String userId;
  final LanguageProvider languageProvider;
  final GlobalKey<ScaffoldState> scaffoldKey;

  const _MobileLayout({
    required this.selectedIndex,
    required this.onItemTapped,
    required this.pages,
    required this.userId,
    required this.languageProvider,
    required this.scaffoldKey,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      key: scaffoldKey,
      drawer: AppDrawer(
        selectedIndex: selectedIndex,
        onItemTapped: onItemTapped,
      ),
      body: IndexedStack(
        index: selectedIndex,
        children: pages,
      ),
      bottomNavigationBar: AppBottomNavBar(
        selectedIndex: selectedIndex,
        onItemTapped: onItemTapped,
        l10n: l10n,
      ),
    );
  }
}

class _TabletLayout extends StatelessWidget {
  final int selectedIndex;
  final Function(int) onItemTapped;
  final List<Widget> pages;
  final String userId;
  final LanguageProvider languageProvider;
  final GlobalKey<ScaffoldState> scaffoldKey;

  const _TabletLayout({
    required this.selectedIndex,
    required this.onItemTapped,
    required this.pages,
    required this.userId,
    required this.languageProvider,
    required this.scaffoldKey,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final divider = isDark ? AppColors.darkBorder : AppColors.borderColor;

    return Scaffold(
      key: scaffoldKey,
      drawer: AppDrawer(
        selectedIndex: selectedIndex,
        onItemTapped: onItemTapped,
      ),
      body: Row(
        children: [
          AppNavigationRail(
            selectedIndex: selectedIndex,
            onDestinationSelected: onItemTapped,
            userId: userId,
          ),
          VerticalDivider(thickness: 1, width: 1, color: divider),
          Expanded(
            child: IndexedStack(
              index: selectedIndex,
              children: pages,
            ),
          ),
        ],
      ),
    );
  }
}

class ModernAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final VoidCallback onProfileTap;
  final Locale currentLocale;
  final LanguageProvider languageProvider;
  final bool showBackButton;

  const ModernAppBar({
    super.key,
    required this.title,
    required this.onProfileTap,
    required this.currentLocale,
    required this.languageProvider,
    this.showBackButton = false,
  });

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: Theme.of(context).appBarTheme.backgroundColor,
      elevation: 0,
      leading: showBackButton
          ? IconButton(
              icon: Icon(
                Icons.arrow_back_rounded,
                color: Theme.of(context).appBarTheme.foregroundColor,
              ),
              onPressed: () => Navigator.of(context).pop(),
            )
          : Builder(
              builder: (context) => IconButton(
                icon: Icon(
                  Icons.menu_rounded,
                  color: Theme.of(context).appBarTheme.foregroundColor,
                ),
                onPressed: () => Scaffold.of(context).openDrawer(),
                tooltip: MaterialLocalizations.of(context).openAppDrawerTooltip,
              ),
            ),
      title: Text(
        title,
        style: GoogleFonts.notoSansEthiopic(
          color: Theme.of(context).appBarTheme.foregroundColor,
          fontSize: 19,
          fontWeight: FontWeight.w600,
        ),
      ),
      actions: [
        IconButton(
          icon: Icon(
            context.watch<ThemeProvider>().isDarkMode(context)
                ? Icons.light_mode_outlined
                : Icons.dark_mode_outlined,
            color: Theme.of(context).appBarTheme.foregroundColor,
          ),
          tooltip: AppLocalizations.of(context)!.settingsTheme,
          onPressed: () => context.read<ThemeProvider>().toggleTheme(),
        ),
      ],
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}

/// Floating Pill Dock Bottom Navigation Bar with crisp Material Rounded icons.
class AppBottomNavBar extends StatelessWidget {
  final int selectedIndex;
  final Function(int) onItemTapped;
  final AppLocalizations l10n;

  const AppBottomNavBar({
    super.key,
    required this.selectedIndex,
    required this.onItemTapped,
    required this.l10n,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor =
        isDark ? AppColors.darkBackground : AppColors.backgroundColor;
    final dockColor = isDark ? AppColors.darkSurface : AppColors.surfaceColor;
    final border = isDark ? AppColors.darkBorder : AppColors.borderColor;
    final activeBg = isDark ? AppColors.darkPrimary : AppColors.primaryColor;
    final activeFg = isDark ? AppColors.darkOnPrimary : AppColors.onPrimary;
    final inactiveColor =
        isDark ? AppColors.textDarkSecondary : AppColors.textSecondary;

    final items = [
      (
        icon: Icons.home_outlined,
        activeIcon: Icons.home_rounded,
        label: 'ዋና ገጽ',
      ),
      (
        icon: Icons.forum_outlined,
        activeIcon: Icons.forum_rounded,
        label: 'መልዕክት',
      ),
      (
        icon: Icons.menu_book_outlined,
        activeIcon: Icons.menu_book_rounded,
        label: 'ትምህርት',
      ),
      (
        icon: Icons.person_outline_rounded,
        activeIcon: Icons.person_rounded,
        label: 'መገለጫ',
      ),
    ];

    return Container(
      color: bgColor,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 6, 16, 12),
          child: Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: dockColor,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: border, width: 1),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: isDark ? 0.35 : 0.06),
                  blurRadius: 18,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Row(
              children: List.generate(items.length, (i) {
                final item = items[i];
                final isSelected = selectedIndex == i;
                return Expanded(
                  flex: isSelected ? 3 : 2,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () {
                      HapticFeedback.selectionClick();
                      onItemTapped(i);
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      curve: Curves.easeOutCubic,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected ? activeBg : Colors.transparent,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            isSelected ? item.activeIcon : item.icon,
                            size: 20,
                            color: isSelected ? activeFg : inactiveColor,
                          ),
                          if (isSelected) ...[
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                item.label,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.notoSansEthiopic(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                  color: activeFg,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
        ),
      ),
    );
  }
}

class AppNavigationRail extends StatelessWidget {
  final int selectedIndex;
  final Function(int) onDestinationSelected;
  final String userId;

  const AppNavigationRail({
    super.key,
    required this.selectedIndex,
    required this.onDestinationSelected,
    required this.userId,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface = isDark ? AppColors.darkSurface : AppColors.surfaceColor;
    final primary = isDark ? AppColors.darkPrimary : AppColors.primaryColor;
    final pill = isDark ? AppColors.darkPrimarySoft : AppColors.primarySoft;
    final inactive =
        isDark ? AppColors.textDarkSecondary : AppColors.textSecondary;
    final gold = isDark ? AppColors.accentDark : AppColors.accentColor;

    return Material(
      color: surface,
      child: NavigationRail(
        selectedIndex: selectedIndex,
        onDestinationSelected: onDestinationSelected,
        backgroundColor: surface,
        labelType: NavigationRailLabelType.all,
        useIndicator: true,
        indicatorColor: pill,
        selectedIconTheme: IconThemeData(color: primary, size: 22),
        unselectedIconTheme: IconThemeData(color: inactive, size: 22),
        selectedLabelTextStyle: GoogleFonts.notoSansEthiopic(
          color: primary,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
        unselectedLabelTextStyle: GoogleFonts.notoSansEthiopic(
          color: inactive,
          fontSize: 11,
          fontWeight: FontWeight.w500,
        ),
        leading: Padding(
          padding: const EdgeInsets.only(top: 12, bottom: 20),
          child: Container(
            width: 44,
            height: 44,
            padding: const EdgeInsets.all(7),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white,
              border: Border.all(color: gold.withValues(alpha: 0.7), width: 1.5),
            ),
            child: Image.asset('assets/images/logo.png', fit: BoxFit.contain),
          ),
        ),
        destinations: const [
          NavigationRailDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: Text('ዋና ገጽ'),
          ),
          NavigationRailDestination(
            icon: Icon(Icons.forum_outlined),
            selectedIcon: Icon(Icons.forum_rounded),
            label: Text('መልዕክት'),
          ),
          NavigationRailDestination(
            icon: Icon(Icons.menu_book_outlined),
            selectedIcon: Icon(Icons.menu_book_rounded),
            label: Text('ትምህርት'),
          ),
          NavigationRailDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded),
            label: Text('መገለጫ'),
          ),
        ],
      ),
    );
  }
}
