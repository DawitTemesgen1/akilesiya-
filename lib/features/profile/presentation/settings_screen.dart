import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax/iconsax.dart';
import 'package:provider/provider.dart';
import 'package:amde_haymanot_abalat_guday/core/constants/app_colors.dart';
import 'package:amde_haymanot_abalat_guday/features/auth/data/auth_service.dart';
import 'package:amde_haymanot_abalat_guday/l10n/app_localizations.dart';
import 'package:amde_haymanot_abalat_guday/core/providers/theme_provider.dart';
import 'package:amde_haymanot_abalat_guday/core/providers/language_provider.dart';
import 'package:amde_haymanot_abalat_guday/core/providers/user_provider.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  static const String _appVersion = '1.0.0';
  static const String _buildNumber = '1';

  void _showChangePasswordDialog(BuildContext context, bool isAmharic) {
    final formKey = GlobalKey<FormState>();
    final currentCtrl = TextEditingController();
    final newCtrl = TextEditingController();
    final confirmCtrl = TextEditingController();
    bool isSubmitting = false;

    showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Text(
            isAmharic ? 'የይለፍ ቃል ቀይር' : 'Change Password',
            style: GoogleFonts.notoSansEthiopic(
                fontWeight: FontWeight.bold, fontSize: 18),
          ),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: currentCtrl,
                  obscureText: true,
                  decoration: InputDecoration(
                    labelText: isAmharic ? 'የአሁኑ የይለፍ ቃል' : 'Current Password',
                    prefixIcon: const Icon(Iconsax.lock, size: 18),
                  ),
                  validator: (v) => (v == null || v.isEmpty)
                      ? (isAmharic ? 'የአሁኑን የይለፍ ቃል ያስገቡ' : 'Required')
                      : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: newCtrl,
                  obscureText: true,
                  decoration: InputDecoration(
                    labelText: isAmharic ? 'አዲስ የይለፍ ቃል' : 'New Password',
                    prefixIcon: const Icon(Iconsax.key, size: 18),
                  ),
                  validator: (v) => (v == null || v.length < 6)
                      ? (isAmharic ? 'ቢያንስ 6 ፊደላት ያስገቡ' : 'Min 6 characters')
                      : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: confirmCtrl,
                  obscureText: true,
                  decoration: InputDecoration(
                    labelText:
                        isAmharic ? 'አዲሱን የይለፍ ቃል ያረጋግጡ' : 'Confirm New Password',
                    prefixIcon: const Icon(Iconsax.tick_circle, size: 18),
                  ),
                  validator: (v) => v != newCtrl.text
                      ? (isAmharic ? 'የይለፍ ቃላት አይመሳሰሉም' : 'Passwords do not match')
                      : null,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: isSubmitting ? null : () => Navigator.of(ctx).pop(),
              child: Text(isAmharic ? 'ሰርዝ' : 'Cancel'),
            ),
            ElevatedButton(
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
                              ? AppColors.successColor
                              : AppColors.errorColor,
                        ),
                      );
                    },
              child: isSubmitting
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white),
                    )
                  : Text(isAmharic ? 'ቀይር' : 'Update'),
            ),
          ],
        ),
      ),
    );
  }

  void _showLogoutDialog(
      BuildContext context, AppLocalizations l10n, bool isAmharic) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          l10n.settingsLogout,
          style: isAmharic
              ? GoogleFonts.notoSansEthiopic(fontWeight: FontWeight.bold)
              : GoogleFonts.poppins(fontWeight: FontWeight.bold),
        ),
        content: Text(
          l10n.settingsLogoutConfirmation,
          style: isAmharic
              ? GoogleFonts.notoSansEthiopic()
              : GoogleFonts.poppins(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(
              l10n.settingsCancel,
              style: isAmharic
                  ? GoogleFonts.notoSansEthiopic()
                  : GoogleFonts.poppins(),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              context.read<UserProvider>().handleLogout();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: Text(
              l10n.settingsConfirm,
              style: isAmharic
                  ? GoogleFonts.notoSansEthiopic()
                  : GoogleFonts.poppins(),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    final languageProvider = context.watch<LanguageProvider>();
    final userProvider = context.watch<UserProvider>();
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final isAmharic = languageProvider.currentLocale.languageCode == 'am';

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          l10n.settingsTitle,
          style: isAmharic
              ? GoogleFonts.notoSansEthiopic(fontWeight: FontWeight.bold)
              : GoogleFonts.poppins(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const SizedBox(height: 24),

          // Appearance Section
          _buildSectionHeader(
              l10n.settingsAppearance, Iconsax.brush_1, isAmharic),
          const SizedBox(height: 12),
          Card(
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                _buildThemeTile(context, themeProvider, l10n, isAmharic),
                const Divider(height: 1),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Language Section
          _buildSectionHeader(
              l10n.settingsLanguage, Iconsax.language_square, isAmharic),
          const SizedBox(height: 12),
          Card(
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child:
                _buildLanguageTile(context, languageProvider, l10n, isAmharic),
          ),
          const SizedBox(height: 24),

          // Account Security Section (Change Password)
          if (userProvider.isLoggedIn) ...[
            _buildSectionHeader(
              isAmharic ? 'የመለያ ደህንነት' : 'Account Security',
              Iconsax.shield_security,
              isAmharic,
            ),
            const SizedBox(height: 12),
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: ListTile(
                leading: const Icon(Iconsax.key),
                title: Text(
                  isAmharic ? 'የይለፍ ቃል ቀይር' : 'Change Password',
                  style: isAmharic
                      ? GoogleFonts.notoSansEthiopic()
                      : GoogleFonts.poppins(),
                ),
                subtitle: Text(
                  isAmharic
                      ? 'የመግቢያ የይለፍ ቃልዎን በማንኛውም ጊዜ ይቀይሩ'
                      : 'Update your account login password',
                  style: GoogleFonts.notoSansEthiopic(fontSize: 12),
                ),
                trailing: const Icon(Iconsax.arrow_right_3, size: 18),
                onTap: () => _showChangePasswordDialog(context, isAmharic),
              ),
            ),
            const SizedBox(height: 24),
          ],

          // About Section
          _buildSectionHeader(
              l10n.settingsAbout, Iconsax.info_circle, isAmharic),
          const SizedBox(height: 12),
          Card(
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: ListTile(
              leading: const Icon(Iconsax.info_circle),
              title: Text(
                l10n.settingsAppVersion,
                style: isAmharic
                    ? GoogleFonts.notoSansEthiopic()
                    : GoogleFonts.poppins(),
              ),
              trailing: Text(
                '$_appVersion ($_buildNumber)',
                style: isAmharic
                    ? GoogleFonts.notoSansEthiopic(
                        color: theme.colorScheme.secondary,
                        fontWeight: FontWeight.bold)
                    : GoogleFonts.poppins(
                        color: theme.colorScheme.secondary,
                        fontWeight: FontWeight.bold),
              ),
            ),
          ),
          const SizedBox(height: 32),

          // Logout Button
          if (userProvider.isLoggedIn)
            ElevatedButton.icon(
              onPressed: () => _showLogoutDialog(context, l10n, isAmharic),
              icon: const Icon(Iconsax.logout),
              label: Text(
                l10n.settingsLogout,
                style: isAmharic
                    ? GoogleFonts.notoSansEthiopic(fontWeight: FontWeight.bold)
                    : GoogleFonts.poppins(fontWeight: FontWeight.bold),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon, bool isAmharic) {
    return Row(
      children: [
        Icon(icon, size: 20),
        const SizedBox(width: 8),
        Text(
          title,
          style: isAmharic
              ? GoogleFonts.notoSansEthiopic(
                  fontSize: 18, fontWeight: FontWeight.bold)
              : GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  Widget _buildThemeTile(BuildContext context, ThemeProvider themeProvider,
      AppLocalizations l10n, bool isAmharic) {
    return ExpansionTile(
      leading: const Icon(Iconsax.moon),
      title: Text(
        l10n.settingsTheme,
        style:
            isAmharic ? GoogleFonts.notoSansEthiopic() : GoogleFonts.poppins(),
      ),
      subtitle: Text(
        _getThemeModeLabel(themeProvider.themeMode, l10n),
        style: isAmharic
            ? GoogleFonts.notoSansEthiopic(
                fontSize: 12, color: Colors.grey[600])
            : GoogleFonts.poppins(fontSize: 12, color: Colors.grey[600]),
      ),
      children: [
        RadioGroup<ThemeMode>(
          groupValue: themeProvider.themeMode,
          onChanged: (value) {
            if (value != null) {
              themeProvider.setThemeMode(value);
            }
          },
          child: Column(
            children: [
              RadioListTile<ThemeMode>(
                title: Text(
                  l10n.settingsThemeLight,
                  style: isAmharic
                      ? GoogleFonts.notoSansEthiopic()
                      : GoogleFonts.poppins(),
                ),
                value: ThemeMode.light,
              ),
              RadioListTile<ThemeMode>(
                title: Text(
                  l10n.settingsThemeDark,
                  style: isAmharic
                      ? GoogleFonts.notoSansEthiopic()
                      : GoogleFonts.poppins(),
                ),
                value: ThemeMode.dark,
              ),
              RadioListTile<ThemeMode>(
                title: Text(
                  l10n.settingsThemeSystem,
                  style: isAmharic
                      ? GoogleFonts.notoSansEthiopic()
                      : GoogleFonts.poppins(),
                ),
                value: ThemeMode.system,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildLanguageTile(
      BuildContext context,
      LanguageProvider languageProvider,
      AppLocalizations l10n,
      bool isAmharic) {
    final currentLang = languageProvider.currentLocale.languageCode;
    return ListTile(
      leading: const Icon(Iconsax.language_square),
      title: Text(
        l10n.settingsCurrentLanguage,
        style:
            isAmharic ? GoogleFonts.notoSansEthiopic() : GoogleFonts.poppins(),
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          DropdownButton<String>(
            value: currentLang,
            items: [
              DropdownMenuItem(
                value: 'am',
                child: Text(
                  l10n.settingsLanguageAmharic,
                  style: isAmharic
                      ? GoogleFonts.notoSansEthiopic()
                      : GoogleFonts.poppins(),
                ),
              ),
              DropdownMenuItem(
                value: 'en',
                child: Text(
                  l10n.settingsLanguageEnglish,
                  style: isAmharic
                      ? GoogleFonts.notoSansEthiopic()
                      : GoogleFonts.poppins(),
                ),
              ),
            ],
            onChanged: (value) {
              if (value != null) {
                languageProvider.setLocale(Locale(value));
              }
            },
          ),
          const SizedBox(width: 8),
          IconButton(
            tooltip: l10n.settingsLanguageToggleTooltip,
            icon: const Icon(Icons.swap_horiz),
            onPressed: () {
              final next = currentLang == 'am' ? 'en' : 'am';
              languageProvider.setLocale(Locale(next));
            },
          ),
        ],
      ),
    );
  }

  String _getThemeModeLabel(ThemeMode mode, AppLocalizations l10n) {
    switch (mode) {
      case ThemeMode.light:
        return l10n.settingsThemeLight;
      case ThemeMode.dark:
        return l10n.settingsThemeDark;
      case ThemeMode.system:
        return l10n.settingsThemeSystem;
    }
  }
}
