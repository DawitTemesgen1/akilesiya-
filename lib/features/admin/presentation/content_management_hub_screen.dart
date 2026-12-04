import 'package:amde_haymanot_abalat_guday/core/constants/app_colors.dart';
import 'package:amde_haymanot_abalat_guday/core/providers/theme_provider.dart';
import 'package:amde_haymanot_abalat_guday/core/providers/user_provider.dart';
import 'package:amde_haymanot_abalat_guday/features/admin/presentation/post_management.dart';
import 'package:amde_haymanot_abalat_guday/features/learning/presentation/learning_admin_screen.dart';
import 'package:amde_haymanot_abalat_guday/shared/widgets/admin_ux_helpers.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

/// Unified Content & Posts Hub:
/// Combines Community Posts Management and Learning Content Management
/// into a single clean 2-tab module with the uniform AppBar Section Admin action.
class ContentManagementHubScreen extends StatelessWidget {
  const ContentManagementHubScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = context.watch<ThemeProvider>().isDarkMode(context);
    final bg = isDark ? AppColors.darkBackground : AppColors.backgroundColor;
    final border = isDark ? AppColors.darkBorder : AppColors.borderColor;
    final accent = isDark ? AppColors.darkPrimary : AppColors.primaryColor;
    final textPrimary =
        isDark ? AppColors.textDarkPrimary : AppColors.textPrimary;
    final textSecondary =
        isDark ? AppColors.textDarkSecondary : AppColors.textSecondary;

    final userProvider = context.watch<UserProvider>();
    final isSuperiorAdmin = userProvider.roles.contains('superior_admin');

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: bg,
        appBar: AppBar(
          backgroundColor: bg,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          iconTheme: IconThemeData(color: textPrimary),
          title: Text(
            'ይዘት እና ጽሑፎች',
            style: GoogleFonts.notoSerifEthiopic(
              fontWeight: FontWeight.w700,
              fontSize: 18,
              color: textPrimary,
            ),
          ),
          actions: [
            if (isSuperiorAdmin)
              AdminUxHelpers.sectionAdminAction(
                context: context,
                tooltip: 'የትምህርት ይዘት አስተዳዳሪዎችን አስተዳድር',
                onPressed: () =>
                    LearningAdminHubScreen.openPromoteAdminsPage(context),
              ),
          ],
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(50),
            child: Container(
              decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: border)),
              ),
              child: TabBar(
                labelColor: accent,
                unselectedLabelColor: textSecondary,
                indicatorColor: accent,
                indicatorWeight: 2.5,
                labelStyle: GoogleFonts.notoSansEthiopic(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                ),
                unselectedLabelStyle: GoogleFonts.notoSansEthiopic(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w500,
                ),
                tabs: const [
                  Tab(text: 'ጽሑፎች'),
                  Tab(text: 'ትምህርታዊ ይዘት'),
                ],
              ),
            ),
          ),
        ),
        body: TabBarView(
          children: [
            const AdminPostManagementScreen(embedded: true),
            LearningAdminHubScreen(
              onDataChanged: () {},
              embedded: true,
            ),
          ],
        ),
      ),
    );
  }
}
