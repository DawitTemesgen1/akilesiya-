import 'package:amde_haymanot_abalat_guday/core/constants/app_colors.dart';
import 'package:amde_haymanot_abalat_guday/core/providers/theme_provider.dart';
import 'package:amde_haymanot_abalat_guday/features/admin/presentation/change_history_screen.dart';
import 'package:amde_haymanot_abalat_guday/features/attendance/presentation/grade_attendance_audit.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

/// Unified School Audit & History Hub (Superior Admin):
/// Combines Attendance, Grades, Role/Admin audit logs and Profile Change History
/// into one clean, flat 4-tab screen.
class SchoolAuditHubScreen extends StatelessWidget {
  const SchoolAuditHubScreen({super.key});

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
      length: 4,
      child: Scaffold(
        backgroundColor: bg,
        appBar: AppBar(
          backgroundColor: bg,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          iconTheme: IconThemeData(color: textPrimary),
          title: Text(
            'ኦዲት እና ታሪክ',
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
                isScrollable: true,
                tabAlignment: TabAlignment.start,
                labelColor: accent,
                unselectedLabelColor: textSecondary,
                indicatorColor: accent,
                indicatorWeight: 2.5,
                labelStyle: GoogleFonts.notoSansEthiopic(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
                unselectedLabelStyle: GoogleFonts.notoSansEthiopic(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
                tabs: const [
                  Tab(text: 'መገኘት'),
                  Tab(text: 'ውጤቶች'),
                  Tab(text: 'አስተዳደር'),
                  Tab(text: 'የመገለጫ ለውጥ'),
                ],
              ),
            ),
          ),
        ),
        body: const TabBarView(
          children: [
            AuditLogListView(logType: 'ATTENDANCE_UPDATE'),
            AuditLogListView(logType: 'GRADE_UPDATE'),
            AuditLogListView(logType: 'ROLE_CHANGE'),
            ChangeHistoryHubScreen(embedded: true),
          ],
        ),
      ),
    );
  }
}
