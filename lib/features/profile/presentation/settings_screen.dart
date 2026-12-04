import 'package:amde_haymanot_abalat_guday/core/constants/app_colors.dart';
import 'package:amde_haymanot_abalat_guday/core/providers/theme_provider.dart';
import 'package:amde_haymanot_abalat_guday/core/providers/user_provider.dart';
import 'package:amde_haymanot_abalat_guday/features/auth/data/auth_service.dart';
import 'package:amde_haymanot_abalat_guday/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  static const String _appVersion = '1.0.0';
  static const String _buildNumber = '1';

  void _showChangePasswordDialog(BuildContext context) {
    final formKey = GlobalKey<FormState>();
    final currentCtrl = TextEditingController();
    final newCtrl = TextEditingController();
    final confirmCtrl = TextEditingController();
    bool isSubmitting = false;

    final isDark = context.read<ThemeProvider>().isDarkMode(context);
    final surface = isDark ? AppColors.darkSurface : AppColors.surfaceColor;
    final primary = isDark ? AppColors.darkPrimary : AppColors.primaryColor;
    final onPrimary = isDark ? AppColors.darkOnPrimary : AppColors.onPrimary;
    final textPrimary =
        isDark ? AppColors.textDarkPrimary : AppColors.textPrimary;

    showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          backgroundColor: surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Text(
            'የይለፍ ቃል ቀይር',
            style: GoogleFonts.notoSerifEthiopic(
              fontWeight: FontWeight.w700,
              fontSize: 18,
              color: textPrimary,
            ),
          ),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: currentCtrl,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'የአሁኑ የይለፍ ቃል',
                    prefixIcon: Icon(Icons.lock_outline_rounded, size: 19),
                  ),
                  validator: (v) =>
                      (v == null || v.isEmpty) ? 'የአሁኑን የይለፍ ቃል ያስገቡ' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: newCtrl,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'አዲስ የይለፍ ቃል',
                    prefixIcon: Icon(Icons.vpn_key_outlined, size: 19),
                  ),
                  validator: (v) =>
                      (v == null || v.length < 6) ? 'ቢያንስ 6 ፊደላት ያስገቡ' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: confirmCtrl,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'አዲሱን የይለፍ ቃል ያረጋግጡ',
                    prefixIcon:
                        Icon(Icons.check_circle_outline_rounded, size: 19),
                  ),
                  validator: (v) =>
                      v != newCtrl.text ? 'የይለፍ ቃላት አይመሳሰሉም' : null,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: isSubmitting ? null : () => Navigator.of(ctx).pop(),
              child: Text(
                'ሰርዝ',
                style: GoogleFonts.notoSansEthiopic(
                  color: isDark
                      ? AppColors.textDarkSecondary
                      : AppColors.textSecondary,
                ),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: primary,
                foregroundColor: onPrimary,
                elevation: 0,
              ),
              onPressed: isSubmitting
                  ? null
                  : () async {
                      if (!formKey.currentState!.validate()) return;
                      setDialogState(() => isSubmitting = true);
                      final res = await AuthService.changePassword(
                        currentPassword: currentCtrl.text,
                        newPassword: newCtrl.text,
                      );
                      if (!ctx.mounted) return;
                      setDialogState(() => isSubmitting = false);
                      Navigator.of(ctx).pop();
                      if (!mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(res['message']?.toString() ?? ''),
                          backgroundColor: res['success'] == true
                              ? AppColors.successLight
                              : AppColors.dangerLight,
                        ),
                      );
                    },
              child: isSubmitting
                  ? SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: onPrimary,
                      ),
                    )
                  : Text(
                      'ቀይር',
                      style: GoogleFonts.notoSansEthiopic(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  void _showLogoutDialog(BuildContext context, AppLocalizations l10n) {
    final isDark = context.read<ThemeProvider>().isDarkMode(context);
    final surface = isDark ? AppColors.darkSurface : AppColors.surfaceColor;
    final danger = isDark ? AppColors.dangerDark : AppColors.dangerLight;
    final textPrimary =
        isDark ? AppColors.textDarkPrimary : AppColors.textPrimary;

    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          l10n.settingsLogout,
          style: GoogleFonts.notoSerifEthiopic(
            fontWeight: FontWeight.w700,
            color: textPrimary,
          ),
        ),
        content: Text(
          l10n.settingsLogoutConfirmation,
          style: GoogleFonts.notoSansEthiopic(color: textPrimary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(
              l10n.settingsCancel,
              style: GoogleFonts.notoSansEthiopic(),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              context.read<UserProvider>().handleLogout();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: danger,
              foregroundColor: Colors.white,
              elevation: 0,
            ),
            child: Text(
              l10n.settingsConfirm,
              style: GoogleFonts.notoSansEthiopic(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    final userProvider = context.watch<UserProvider>();
    final l10n = AppLocalizations.of(context)!;
    final isDark = themeProvider.isDarkMode(context);

    final bgColor =
        isDark ? AppColors.darkBackground : AppColors.backgroundColor;
    final surface = isDark ? AppColors.darkSurface : AppColors.surfaceColor;
    final border = isDark ? AppColors.darkBorder : AppColors.borderColor;
    final primary = isDark ? AppColors.darkPrimary : AppColors.primaryColor;
    final primarySoft =
        isDark ? AppColors.darkPrimarySoft : AppColors.primarySoft;
    final onPrimary = isDark ? AppColors.darkOnPrimary : AppColors.onPrimary;
    final textPrimary =
        isDark ? AppColors.textDarkPrimary : AppColors.textPrimary;
    final textSecondary =
        isDark ? AppColors.textDarkSecondary : AppColors.textSecondary;
    final danger = isDark ? AppColors.dangerDark : AppColors.dangerLight;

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
            onPressed: () => Navigator.pop(context),
          ),
        ),
        title: Text(
          l10n.settingsTitle,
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
          constraints: const BoxConstraints(maxWidth: 640),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 40),
            children: [
              // 1. Appearance / Theme Mode
              _SectionTitle(title: l10n.settingsAppearance, color: textSecondary),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: primarySoft,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            isDark
                                ? Icons.dark_mode_outlined
                                : Icons.light_mode_outlined,
                            size: 19,
                            color: primary,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l10n.settingsTheme,
                                style: GoogleFonts.notoSansEthiopic(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: textPrimary,
                                ),
                              ),
                              Text(
                                isDark
                                    ? 'ጥቁር ድንጋይ (ጨለማ ገጽታ)'
                                    : 'ላሊበላ ቀይ (ብርሃን ገጽታ)',
                                style: GoogleFonts.notoSansEthiopic(
                                  fontSize: 11.5,
                                  color: textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: _ThemeOptionButton(
                            label: 'ብርሃን',
                            icon: Icons.light_mode_outlined,
                            selected: themeProvider.themeMode == ThemeMode.light,
                            primary: primary,
                            onPrimary: onPrimary,
                            mutedBg: isDark
                                ? AppColors.darkSurface2
                                : AppColors.surfaceMuted,
                            textColor: textSecondary,
                            onTap: () =>
                                themeProvider.setThemeMode(ThemeMode.light),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _ThemeOptionButton(
                            label: 'ጨለማ',
                            icon: Icons.dark_mode_outlined,
                            selected: themeProvider.themeMode == ThemeMode.dark,
                            primary: primary,
                            onPrimary: onPrimary,
                            mutedBg: isDark
                                ? AppColors.darkSurface2
                                : AppColors.surfaceMuted,
                            textColor: textSecondary,
                            onTap: () =>
                                themeProvider.setThemeMode(ThemeMode.dark),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _ThemeOptionButton(
                            label: 'ስርዓት',
                            icon: Icons.brightness_auto_rounded,
                            selected:
                                themeProvider.themeMode == ThemeMode.system,
                            primary: primary,
                            onPrimary: onPrimary,
                            mutedBg: isDark
                                ? AppColors.darkSurface2
                                : AppColors.surfaceMuted,
                            textColor: textSecondary,
                            onTap: () =>
                                themeProvider.setThemeMode(ThemeMode.system),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),

              // 2. Account Security (Change Password)
              if (userProvider.isLoggedIn) ...[
                _SectionTitle(title: 'የመለያ ደህንነት', color: textSecondary),
                const SizedBox(height: 10),
                Container(
                  decoration: BoxDecoration(
                    color: surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: border),
                  ),
                  child: ListTile(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    leading: Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: primarySoft,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        Icons.vpn_key_outlined,
                        size: 19,
                        color: primary,
                      ),
                    ),
                    title: Text(
                      'የይለፍ ቃል ቀይር',
                      style: GoogleFonts.notoSansEthiopic(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: textPrimary,
                      ),
                    ),
                    subtitle: Text(
                      'የመግቢያ የይለፍ ቃልዎን በማንኛውም ጊዜ ይቀይሩ',
                      style: GoogleFonts.notoSansEthiopic(
                        fontSize: 11.5,
                        color: textSecondary,
                      ),
                    ),
                    trailing: Icon(
                      Icons.chevron_right_rounded,
                      color: textSecondary,
                    ),
                    onTap: () => _showChangePasswordDialog(context),
                  ),
                ),
                const SizedBox(height: 22),
              ],

              // 3. About App
              _SectionTitle(title: l10n.settingsAbout, color: textSecondary),
              const SizedBox(height: 10),
              Container(
                decoration: BoxDecoration(
                  color: surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: border),
                ),
                child: ListTile(
                  leading: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: primarySoft,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      Icons.info_outline_rounded,
                      size: 19,
                      color: primary,
                    ),
                  ),
                  title: Text(
                    l10n.settingsAppVersion,
                    style: GoogleFonts.notoSansEthiopic(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: textPrimary,
                    ),
                  ),
                  trailing: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: primarySoft,
                      borderRadius: BorderRadius.circular(99),
                    ),
                    child: Text(
                      'v$_appVersion ($_buildNumber)',
                      style: TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: primary,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 28),

              // 4. Logout CTA
              if (userProvider.isLoggedIn)
                SizedBox(
                  height: 50,
                  child: OutlinedButton.icon(
                    onPressed: () => _showLogoutDialog(context, l10n),
                    icon: Icon(Icons.logout_rounded, size: 19, color: danger),
                    label: Text(
                      l10n.settingsLogout,
                      style: GoogleFonts.notoSansEthiopic(
                        fontWeight: FontWeight.w700,
                        fontSize: 14.5,
                        color: danger,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      backgroundColor: danger.withValues(
                        alpha: isDark ? 0.14 : 0.08,
                      ),
                      side: BorderSide(color: danger.withValues(alpha: 0.35)),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  final Color color;

  const _SectionTitle({required this.title, required this.color});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Text(
        title,
        style: GoogleFonts.notoSansEthiopic(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }
}

class _ThemeOptionButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final Color primary;
  final Color onPrimary;
  final Color mutedBg;
  final Color textColor;
  final VoidCallback onTap;

  const _ThemeOptionButton({
    required this.label,
    required this.icon,
    required this.selected,
    required this.primary,
    required this.onPrimary,
    required this.mutedBg,
    required this.textColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(11),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
        decoration: BoxDecoration(
          color: selected ? primary : mutedBg,
          borderRadius: BorderRadius.circular(11),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 16, color: selected ? onPrimary : textColor),
            const SizedBox(width: 5),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.notoSansEthiopic(
                  fontSize: 11.5,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                  color: selected ? onPrimary : textColor,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
