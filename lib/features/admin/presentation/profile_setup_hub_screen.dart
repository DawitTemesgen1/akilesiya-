import 'package:amde_haymanot_abalat_guday/core/constants/app_colors.dart';
import 'package:amde_haymanot_abalat_guday/core/providers/theme_provider.dart';
import 'package:amde_haymanot_abalat_guday/features/admin/presentation/manage_custom_structure.dart';
import 'package:amde_haymanot_abalat_guday/features/admin/presentation/profile_template_builder.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

/// Unified Profile Setup Hub (Superior Admin):
/// Combines Custom Profile Fields Builder and Profile View Visibility settings
/// into a single clean 2-tab screen.
class ProfileSetupHubScreen extends StatelessWidget {
  const ProfileSetupHubScreen({super.key});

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
            'የመገለጫ ቅንብር',
            style: GoogleFonts.notoSerifEthiopic(
              fontWeight: FontWeight.w700,
              fontSize: 18,
              color: textPrimary,
            ),
          ),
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
                  Tab(text: 'ብጁ መስኮች'),
                  Tab(text: 'የእይታ ቅንብር'),
                ],
              ),
            ),
          ),
        ),
        body: const TabBarView(
          children: [
            ProfileTemplateBuilderScreen(embedded: true),
            CustomizeProfileViewScreen(embedded: true),
          ],
        ),
      ),
    );
  }
}
