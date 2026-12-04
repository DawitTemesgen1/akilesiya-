import 'package:amde_haymanot_abalat_guday/core/constants/app_colors.dart';
import 'package:amde_haymanot_abalat_guday/core/providers/theme_provider.dart';
import 'package:amde_haymanot_abalat_guday/features/admin/presentation/change_history_screen.dart';
import 'package:amde_haymanot_abalat_guday/features/admin/presentation/create_member_screen.dart';
import 'package:amde_haymanot_abalat_guday/features/admin/presentation/manage_custom_structure.dart';
import 'package:amde_haymanot_abalat_guday/features/admin/presentation/member_management_cockpit.dart';
import 'package:amde_haymanot_abalat_guday/features/admin/presentation/profile_template_builder.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

class AdminHubScreen extends StatelessWidget {
  const AdminHubScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = context.watch<ThemeProvider>().isDarkMode(context);
    final bgColor =
        isDark ? AppColors.darkBackground : AppColors.backgroundColor;
    final surface = isDark ? AppColors.darkSurface : AppColors.surfaceColor;
    final border = isDark ? AppColors.darkBorder : AppColors.borderColor;
    final primary = isDark ? AppColors.darkPrimary : AppColors.primaryColor;
    final primarySoft =
        isDark ? AppColors.darkPrimarySoft : AppColors.primarySoft;
    final textPrimary =
        isDark ? AppColors.textDarkPrimary : AppColors.textPrimary;
    final textSecondary =
        isDark ? AppColors.textDarkSecondary : AppColors.textSecondary;

    final cards = [
      (
        icon: Icons.person_add_alt_1_rounded,
        title: 'አዲስ አባል መመዝገቢያ',
        subtitle: 'አዲስ አባል ይመዝግቡ፣ የአባል መለያ ቁጥር እና የይለፍ ቃል ይፍጠሩ።',
        page: const CreateMemberScreen(),
      ),
      (
        icon: Icons.manage_accounts_rounded,
        title: 'የአባላት አስተዳደር ኮክፒት',
        subtitle: 'አጠቃላይ የአባላት መረጃን ያስተዳድሩ፣ ያጽድቁ እና የአገልግሎት ሁኔታን ይቆጣጠሩ።',
        page: const MemberManagementCockpit(),
      ),
      (
        icon: Icons.tune_rounded,
        title: 'የመገለጫ አብነት ግንባታ',
        subtitle: 'እንደ ትውልድ እና የአባልነት ደረጃ ያሉ ብጁ መስኮችን ይፍጠሩ እና ያስተዳድሩ።',
        page: const ProfileTemplateBuilderScreen(),
      ),
      (
        icon: Icons.visibility_outlined,
        title: 'የመገለጫ እይታን ያብጁ',
        subtitle: 'በተጠቃሚ መገለጫ ገጽ ላይ ያሉትን ክፍሎች አሳይ ወይም ደብቅ።',
        page: const CustomizeProfileViewScreen(),
      ),
      (
        icon: Icons.history_rounded,
        title: 'የተጠቃሚ እንቅስቃሴ መዝገብ',
        subtitle: 'በተጠቃሚ መገለጫ ላይ የተደረጉ ለውጦችን ታሪክ ይመልከቱ።',
        page: const ChangeHistoryHubScreen(),
      ),
    ];

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: bgColor,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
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
        title: Text(
          'የአስተዳዳሪ ማዕከል',
          style: GoogleFonts.notoSerifEthiopic(
            fontWeight: FontWeight.w700,
            fontSize: 19,
            color: textPrimary,
          ),
        ),
        centerTitle: false,
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 36),
            itemCount: cards.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final item = cards[index];
              return InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => item.page),
                ),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: border),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 46,
                        height: 46,
                        decoration: BoxDecoration(
                          color: primarySoft,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(item.icon, size: 22, color: primary),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.title,
                              style: GoogleFonts.notoSansEthiopic(
                                fontWeight: FontWeight.w700,
                                fontSize: 15,
                                color: textPrimary,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              item.subtitle,
                              style: GoogleFonts.notoSansEthiopic(
                                fontSize: 12,
                                color: textSecondary,
                                height: 1.45,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Icon(
                        Icons.chevron_right_rounded,
                        color: textSecondary,
                        size: 20,
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
