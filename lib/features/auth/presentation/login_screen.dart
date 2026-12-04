// lib/screens/login.dart

import 'package:amde_haymanot_abalat_guday/core/constants/app_colors.dart';
import 'package:amde_haymanot_abalat_guday/l10n/app_localizations.dart';
import 'package:amde_haymanot_abalat_guday/core/providers/language_provider.dart';
import 'package:amde_haymanot_abalat_guday/core/providers/tenant_provider.dart';
import 'package:amde_haymanot_abalat_guday/core/providers/theme_provider.dart';
import 'package:amde_haymanot_abalat_guday/core/providers/user_provider.dart';
import 'package:amde_haymanot_abalat_guday/features/auth/data/auth_service.dart';
import 'package:amde_haymanot_abalat_guday/features/system_admin/data/tenant_service.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

class Login extends StatefulWidget {
  const Login({super.key});

  @override
  State<Login> createState() => _LoginState();
}

class _LoginState extends State<Login> {
  final _formKey = GlobalKey<FormState>();
  final _memberIdController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;
  bool _obscurePassword = true;

  String? _selectedTenantId;
  String? _selectedTenantName;
  List<TenantSummary> _tenants = [];
  bool _tenantsLoading = true;
  String? _tenantsError;

  @override
  void initState() {
    super.initState();
    _loadTenants();
  }

  Future<void> _loadTenants() async {
    setState(() {
      _tenantsLoading = true;
      _tenantsError = null;
    });
    try {
      final tenants = await TenantService.getTenants();
      if (!mounted) return;
      setState(() {
        _tenants = tenants;
        if (tenants.isNotEmpty) {
          _selectedTenantId = tenants.first.id;
          _selectedTenantName = tenants.first.name;
        }
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _tenantsError = 'LOAD_ERROR');
    } finally {
      if (mounted) setState(() => _tenantsLoading = false);
    }
  }

  @override
  void dispose() {
    _memberIdController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _signIn() async {
    final l10n = AppLocalizations.of(context)!;
    if (!_formKey.currentState!.validate()) return;
    if (_selectedTenantName == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.loginSelectSchoolError),
          backgroundColor: AppColors.errorColor,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    final memberId = _memberIdController.text.trim();
    final password = _passwordController.text;

    final result = await AuthService.login(
      memberId: memberId,
      password: password,
      tenantName: _selectedTenantName!,
    );

    if (!mounted) return;

    if (result['success'] == true) {
      final data = result['data'];
      if (data != null && data['tenant'] != null) {
        context
            .read<TenantProvider>()
            .setTenant(data['tenant'] as Map<String, dynamic>);
      }
      await context.read<UserProvider>().handleSuccessfulAuth();
      if (mounted) context.go('/home');
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${result['message']}'),
          backgroundColor: AppColors.errorColor,
        ),
      );
    }

    if (mounted) setState(() => _isLoading = false);
  }

  void _togglePasswordVisibility() {
    setState(() => _obscurePassword = !_obscurePassword);
  }

  void _showAdminResetDialog(BuildContext context) {
    final isAmharic = Localizations.localeOf(context).languageCode == 'am';
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            const Icon(Icons.admin_panel_settings_outlined,
                color: AppColors.primaryColor),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                isAmharic ? 'የይለፍ ቃል ዳግም ማስጀመር' : 'Password Reset',
                style: GoogleFonts.notoSansEthiopic(
                    fontSize: 17, fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
        content: Text(
          isAmharic
              ? 'የይለፍ ቃልዎን ወይም የአባል መለያ ቁጥርዎን (Member ID) ከረሱ እባክዎ የሰንበት ትምህርት ቤቱን አስተዳዳሪ ያነጋግሩ። አስተዳዳሪው አዲስ የይለፍ ቃል ይሰጥዎታል።'
              : 'If you forgot your password or Member ID, please contact your Sunday School administrator to reset your password.',
          style: GoogleFonts.notoSansEthiopic(fontSize: 13.5, height: 1.5),
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryColor,
              foregroundColor: Colors.white,
              elevation: 0,
            ),
            child: Text(
              isAmharic ? 'እሺ' : 'OK',
              style: GoogleFonts.notoSansEthiopic(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopControls(BuildContext context, bool isDark) {
    final surfaceColor =
        isDark ? AppColors.darkSurface : AppColors.surfaceColor;
    final borderColor = isDark ? AppColors.borderDark : AppColors.borderLight;
    final primary = isDark ? AppColors.darkPrimary : AppColors.primaryColor;
    final textPrimary =
        isDark ? AppColors.textDarkPrimary : AppColors.textPrimary;

    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Container(
          decoration: BoxDecoration(
            color: surfaceColor,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: borderColor),
          ),
          child: InkWell(
            onTap: () => context.read<ThemeProvider>().toggleTheme(),
            borderRadius: BorderRadius.circular(20),
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Icon(
                isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
                size: 18,
                color: primary,
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Consumer<LanguageProvider>(
          builder: (context, languageProvider, child) {
            final isAmharic =
                languageProvider.currentLocale.languageCode == 'am';
            return Container(
              decoration: BoxDecoration(
                color: surfaceColor,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: borderColor),
              ),
              child: InkWell(
                onTap: () => languageProvider.toggleLocale(),
                borderRadius: BorderRadius.circular(20),
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.language, size: 18, color: primary),
                      const SizedBox(width: 6),
                      Text(
                        isAmharic ? 'English' : 'አማርኛ',
                        style: GoogleFonts.poppins(
                          color: textPrimary,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final bgColor =
        isDark ? AppColors.darkBackground : AppColors.backgroundColor;
    final surfaceColor =
        isDark ? AppColors.darkSurface : AppColors.surfaceColor;
    final borderColor = isDark ? AppColors.borderDark : AppColors.borderLight;
    final primary = isDark ? AppColors.darkPrimary : AppColors.primaryColor;
    final buttonBg =
        isDark ? AppColors.darkPrimaryButton : AppColors.primaryColor;
    final goldAccent = isDark ? AppColors.accentDark : AppColors.accentColor;
    final textPrimary =
        isDark ? AppColors.textDarkPrimary : AppColors.textPrimary;
    final textSecondary =
        isDark ? AppColors.textDarkSecondary : AppColors.textSecondary;

    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: Column(
          children: [
            // Dedicated top bar — prevents language toggle from overlapping logo
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: _buildTopControls(context, isDark),
            ),
            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 420),
                    child: Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: surfaceColor,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: borderColor),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF0F172A)
                                .withValues(alpha: isDark ? 0.25 : 0.04),
                            blurRadius: 20,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // Logo Badge
                            Center(
                              child: Hero(
                                tag: 'app_logo',
                                child: Container(
                                  height: 84,
                                  width: 84,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: Colors.white,
                                    border: Border.all(
                                      color: goldAccent.withValues(alpha: 0.5),
                                      width: 1.5,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: const Color(0xFF0F172A)
                                            .withValues(alpha: 0.08),
                                        blurRadius: 12,
                                        offset: const Offset(0, 4),
                                      ),
                                    ],
                                  ),
                                  padding: const EdgeInsets.all(14),
                                  child: Image.asset(
                                    'assets/images/logo.png',
                                    fit: BoxFit.contain,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 20),

                            Text(
                              l10n.loginWelcome,
                              textAlign: TextAlign.center,
                              style: GoogleFonts.notoSansEthiopic(
                                fontSize: 24,
                                fontWeight: FontWeight.w700,
                                color: textPrimary,
                                height: 1.35,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              Localizations.localeOf(context).languageCode ==
                                      'am'
                                  ? 'በአባል መለያ ቁጥርዎ እና በይለፍ ቃልዎ ይግቡ'
                                  : 'Sign in with your Member ID and password',
                              textAlign: TextAlign.center,
                              style: GoogleFonts.notoSansEthiopic(
                                fontSize: 14,
                                color: textSecondary,
                                height: 1.4,
                              ),
                            ),
                            const SizedBox(height: 28),

                            _buildTenantsDropdown(isDark),
                            const SizedBox(height: 16),

                            TextFormField(
                              controller: _memberIdController,
                              style: TextStyle(color: textPrimary),
                              decoration: _buildInputDecoration(
                                isDark: isDark,
                                labelText: Localizations.localeOf(context)
                                            .languageCode ==
                                        'am'
                                    ? 'የአባል መለያ ቁጥር (ለምሳሌ AMDE/0001/19)'
                                    : 'Member ID (e.g. AMDE/0001/19)',
                                prefixIcon: Icons.badge_outlined,
                              ),
                              textInputAction: TextInputAction.next,
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return l10n.errorRequiredField;
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 16),

                            TextFormField(
                              controller: _passwordController,
                              style: TextStyle(color: textPrimary),
                              decoration: _buildInputDecoration(
                                isDark: isDark,
                                labelText: l10n.loginPassword,
                                prefixIcon: Icons.lock_outline,
                                isPassword: true,
                              ),
                              obscureText: _obscurePassword,
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return l10n.errorRequiredField;
                                }
                                if (value.length < 6) {
                                  return l10n.errorPasswordTooShort;
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 8),

                            Align(
                              alignment: Alignment.centerRight,
                              child: TextButton(
                                onPressed: () => _showAdminResetDialog(context),
                                child: Text(
                                  l10n.loginForgotPassword,
                                  style: GoogleFonts.notoSansEthiopic(
                                    color: primary,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),

                            ElevatedButton(
                              onPressed: _isLoading ? null : _signIn,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: buttonBg,
                                foregroundColor: Colors.white,
                                padding:
                                    const EdgeInsets.symmetric(vertical: 16),
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: _isLoading
                                  ? const SizedBox(
                                      width: 22,
                                      height: 22,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2.5,
                                        color: Colors.white,
                                      ),
                                    )
                                  : Text(
                                      l10n.loginButton,
                                      style: GoogleFonts.notoSansEthiopic(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                            ),
                            const SizedBox(height: 20),

                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 10),
                              decoration: BoxDecoration(
                                color: isDark
                                    ? AppColors.inputFillDark
                                    : AppColors.backgroundColor,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: borderColor),
                              ),
                              child: Row(
                                children: [
                                  Icon(Icons.info_outline,
                                      size: 16, color: primary),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      Localizations.localeOf(context)
                                                  .languageCode ==
                                              'am'
                                          ? 'መለያ ቁጥር ወይም የይለፍ ቃል ከረሱ የሰንበት ትምህርት ቤቱን አስተዳዳሪ ያነጋግሩ።'
                                          : 'Need an account or password reset? Contact your Sunday School administrator.',
                                      style: GoogleFonts.notoSansEthiopic(
                                        color: textSecondary,
                                        fontSize: 12,
                                        height: 1.4,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  InputDecoration _buildInputDecoration({
    required bool isDark,
    required String labelText,
    required IconData prefixIcon,
    bool isPassword = false,
  }) {
    final primary = isDark ? AppColors.darkPrimary : AppColors.primaryColor;
    final fillColor =
        isDark ? AppColors.inputFillDark : AppColors.backgroundColor;
    final borderColor = isDark ? AppColors.borderDark : AppColors.borderLight;
    final subtleColor =
        isDark ? AppColors.textDarkSecondary : AppColors.textSecondary;

    return InputDecoration(
      labelText: labelText,
      labelStyle: TextStyle(color: subtleColor, fontSize: 14),
      floatingLabelStyle:
          TextStyle(color: primary, fontWeight: FontWeight.w600),
      prefixIcon: Icon(prefixIcon, color: primary, size: 20),
      suffixIcon: isPassword
          ? IconButton(
              icon: Icon(
                _obscurePassword
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined,
                color: subtleColor,
                size: 20,
              ),
              onPressed: _togglePasswordVisibility,
            )
          : null,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: borderColor),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: borderColor),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: primary, width: 1.5),
      ),
      filled: true,
      fillColor: fillColor,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
    );
  }

  Widget _buildTenantsDropdown(bool isDark) {
    final l10n = AppLocalizations.of(context)!;
    final primary = isDark ? AppColors.darkPrimary : AppColors.primaryColor;
    final surfaceColor =
        isDark ? AppColors.darkSurface : AppColors.surfaceColor;
    final textPrimary =
        isDark ? AppColors.textDarkPrimary : AppColors.textPrimary;
    final textSecondary =
        isDark ? AppColors.textDarkSecondary : AppColors.textSecondary;

    final dropdownDecoration = _buildInputDecoration(
      isDark: isDark,
      labelText: l10n.loginSchoolName,
      prefixIcon: Icons.school_outlined,
    );

    if (_tenantsLoading) {
      return DropdownButtonFormField<String>(
        hint: Text(
          l10n.loginLoadingSchools,
          style: TextStyle(color: textSecondary),
        ),
        decoration: dropdownDecoration,
        items: const [],
        onChanged: null,
        icon: SizedBox(
          width: 18,
          height: 18,
          child: CircularProgressIndicator(strokeWidth: 2, color: primary),
        ),
      );
    }

    if (_tenantsError != null || _tenants.isEmpty) {
      return Column(
        children: [
          DropdownButtonFormField<String>(
            hint: Text(
              l10n.loginNoSchoolsAvailable,
              style: TextStyle(color: textSecondary),
            ),
            decoration: dropdownDecoration.copyWith(
              prefixIcon: const Icon(
                Icons.error_outline,
                color: AppColors.warningColor,
              ),
            ),
            items: const [],
            onChanged: null,
          ),
          Padding(
            padding: const EdgeInsets.only(top: 8.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    _tenantsError == 'LOAD_ERROR'
                        ? l10n.loginLoadSchoolsError
                        : (_tenantsError ?? l10n.loginNoSchoolsFound),
                    style: const TextStyle(
                      color: AppColors.warningColor,
                      fontSize: 12,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: _loadTenants,
                  child: Text(
                    l10n.retryButton,
                    style: TextStyle(
                      color: primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          )
        ],
      );
    }

    return DropdownButtonFormField<String>(
      initialValue: _selectedTenantId,
      hint: Text(
        l10n.loginSchoolName,
        style: TextStyle(color: textSecondary),
      ),
      isExpanded: true,
      items: _tenants
          .map(
            (tenant) => DropdownMenuItem(
              value: tenant.id,
              child: Text(
                tenant.name,
                style: TextStyle(color: textPrimary, fontSize: 14),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          )
          .toList(),
      onChanged: (value) {
        if (value != null) {
          final selectedTenant = _tenants.firstWhere((t) => t.id == value);
          setState(() {
            _selectedTenantId = value;
            _selectedTenantName = selectedTenant.name;
          });
        }
      },
      dropdownColor: surfaceColor,
      icon: Icon(Icons.keyboard_arrow_down_rounded, color: primary),
      style: TextStyle(color: textPrimary, fontSize: 14),
      validator: (value) => value == null ? l10n.errorRequiredField : null,
      decoration: dropdownDecoration,
    );
  }
}
