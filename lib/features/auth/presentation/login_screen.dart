// lib/features/auth/presentation/login_screen.dart

import 'package:amde_haymanot_abalat_guday/core/constants/app_colors.dart';
import 'package:amde_haymanot_abalat_guday/core/providers/tenant_provider.dart';
import 'package:amde_haymanot_abalat_guday/core/providers/theme_provider.dart';
import 'package:amde_haymanot_abalat_guday/core/providers/user_provider.dart';
import 'package:amde_haymanot_abalat_guday/features/auth/data/auth_service.dart';
import 'package:amde_haymanot_abalat_guday/features/system_admin/data/tenant_service.dart';
import 'package:amde_haymanot_abalat_guday/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax/iconsax.dart';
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
    } catch (_) {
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

    final result = await AuthService.login(
      memberId: _memberIdController.text.trim(),
      password: _passwordController.text,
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

  void _showAdminResetDialog(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        title: Text(
          'የይለፍ ቃል ዳግም ማስጀመር',
          style: GoogleFonts.notoSerifEthiopic(
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
        content: Text(
          'የይለፍ ቃልዎን ወይም የአባል መለያ ቁጥርዎን ከረሱ የሰንበት ትምህርት ቤቱን አስተዳዳሪ ያነጋግሩ። አስተዳዳሪው አዲስ የይለፍ ቃል ይሰጥዎታል።',
          style: GoogleFonts.notoSansEthiopic(fontSize: 14, height: 1.55),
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
              'እሺ',
              style: GoogleFonts.notoSansEthiopic(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final bgColor =
        isDark ? AppColors.darkBackground : AppColors.backgroundColor;
    final primary = isDark ? AppColors.darkPrimary : AppColors.primaryColor;
    final buttonBg =
        isDark ? AppColors.darkPrimary : AppColors.primaryColor;
    final buttonFg =
        isDark ? AppColors.darkOnPrimary : AppColors.onPrimary;
    final textPrimary =
        isDark ? AppColors.textDarkPrimary : AppColors.textPrimary;
    final textSecondary =
        isDark ? AppColors.textDarkSecondary : AppColors.textSecondary;
    final borderColor = isDark ? AppColors.borderDark : AppColors.borderLight;

    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: Column(
          children: [
            // Clean minimal top bar (Back + Theme Toggle)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () {
                      if (context.canPop()) {
                        context.pop();
                      } else {
                        context.go('/start');
                      }
                    },
                    icon: Icon(Iconsax.arrow_left, size: 20, color: textPrimary),
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: () =>
                        context.read<ThemeProvider>().toggleTheme(),
                    tooltip: isDark ? 'ብርሃን ገጽታ' : 'ጨለማ ገጽታ',
                    icon: Icon(
                      isDark
                          ? Icons.light_mode_outlined
                          : Icons.dark_mode_outlined,
                      size: 20,
                      color: textSecondary,
                    ),
                  ),
                ],
              ),
            ),

            // Direct-on-canvas editorial form (zero boxy outer card clutter)
            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(28, 8, 28, 32),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 400),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Left-aligned emblem + Ge'ez Serif Heading
                          Align(
                            alignment: Alignment.centerLeft,
                            child: Hero(
                              tag: 'app_logo',
                              child: Container(
                                width: 58,
                                height: 58,
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Colors.white,
                                  border: Border.all(color: borderColor),
                                ),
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
                            style: GoogleFonts.notoSerifEthiopic(
                              fontSize: 28,
                              fontWeight: FontWeight.w700,
                              color: textPrimary,
                              height: 1.25,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'በአባል መለያ ቁጥርዎ እና በይለፍ ቃልዎ ይግቡ',
                            style: GoogleFonts.notoSansEthiopic(
                              fontSize: 14,
                              color: textSecondary,
                              height: 1.5,
                            ),
                          ),
                          const SizedBox(height: 30),

                          // 1. Sunday School
                          _buildLabel(l10n.loginSchoolName, textPrimary),
                          const SizedBox(height: 6),
                          _buildTenantsDropdown(isDark),
                          const SizedBox(height: 18),

                          // 2. Member ID
                          _buildLabel('የአባል መለያ ቁጥር', textPrimary),
                          const SizedBox(height: 6),
                          TextFormField(
                            controller: _memberIdController,
                            style: GoogleFonts.notoSansEthiopic(
                              color: textPrimary,
                              fontSize: 15,
                              fontWeight: FontWeight.w500,
                            ),
                            decoration: _buildInputDecoration(
                              isDark: isDark,
                              hintText: 'AMDE/0001/19',
                              prefixIcon: Iconsax.personalcard,
                            ),
                            textInputAction: TextInputAction.next,
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return l10n.errorRequiredField;
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 18),

                          // 3. Password
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              _buildLabel(l10n.loginPassword, textPrimary),
                              GestureDetector(
                                onTap: () => _showAdminResetDialog(context),
                                child: Text(
                                  l10n.loginForgotPassword,
                                  style: GoogleFonts.notoSansEthiopic(
                                    color: primary,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 12.5,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          TextFormField(
                            controller: _passwordController,
                            style: TextStyle(color: textPrimary, fontSize: 15),
                            decoration: _buildInputDecoration(
                              isDark: isDark,
                              hintText: '••••••••',
                              prefixIcon: Iconsax.lock,
                              isPassword: true,
                            ),
                            obscureText: _obscurePassword,
                            textInputAction: TextInputAction.done,
                            onFieldSubmitted: (_) =>
                                _isLoading ? null : _signIn(),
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
                          const SizedBox(height: 28),

                          // Crisp primary CTA
                          SizedBox(
                            height: 52,
                            child: ElevatedButton(
                              onPressed: _isLoading ? null : _signIn,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: buttonBg,
                                foregroundColor: buttonFg,
                                elevation: 0,
                                shadowColor: Colors.transparent,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: _isLoading
                                  ? SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2.5,
                                        color: buttonFg,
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
                          ),
                          const SizedBox(height: 20),

                          Text(
                            'መለያ ቁጥር ወይም የይለፍ ቃል ከረሱ የሰንበት ትምህርት ቤቱን አስተዳዳሪ ያነጋግሩ',
                            textAlign: TextAlign.center,
                            style: GoogleFonts.notoSansEthiopic(
                              color: textSecondary,
                              fontSize: 12.5,
                              height: 1.5,
                            ),
                          ),
                        ],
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

  Widget _buildLabel(String text, Color textColor) {
    return Text(
      text,
      style: GoogleFonts.notoSansEthiopic(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: textColor,
      ),
    );
  }

  InputDecoration _buildInputDecoration({
    required bool isDark,
    required String hintText,
    required IconData prefixIcon,
    bool isPassword = false,
  }) {
    final primary = isDark ? AppColors.darkPrimary : AppColors.primaryColor;
    final fillColor =
        isDark ? AppColors.inputFillDark : AppColors.inputFillLight;
    final borderColor = isDark ? AppColors.borderDark : AppColors.borderLight;
    final subtleColor =
        isDark ? AppColors.textDarkSecondary : AppColors.textMuted;

    return InputDecoration(
      hintText: hintText,
      hintStyle: TextStyle(color: subtleColor, fontSize: 14),
      prefixIcon: Icon(prefixIcon, color: primary, size: 19),
      suffixIcon: isPassword
          ? IconButton(
              icon: Icon(
                _obscurePassword ? Iconsax.eye : Iconsax.eye_slash,
                color: subtleColor,
                size: 19,
              ),
              onPressed: () =>
                  setState(() => _obscurePassword = !_obscurePassword),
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
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 15),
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
      hintText: l10n.loginSchoolName,
      prefixIcon: Iconsax.building_4,
    );

    if (_tenantsLoading) {
      return DropdownButtonFormField<String>(
        isExpanded: true,
        hint: Text(
          l10n.loginLoadingSchools,
          style: TextStyle(color: textSecondary, fontSize: 13.5),
          overflow: TextOverflow.ellipsis,
          maxLines: 1,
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
            isExpanded: true,
            hint: Text(
              l10n.loginNoSchoolsAvailable,
              style: TextStyle(color: textSecondary, fontSize: 13.5),
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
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
            padding: const EdgeInsets.only(top: 6),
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
        style: TextStyle(color: textSecondary, fontSize: 14),
      ),
      isExpanded: true,
      items: _tenants
          .map(
            (tenant) => DropdownMenuItem(
              value: tenant.id,
              child: Text(
                tenant.name,
                style: GoogleFonts.notoSansEthiopic(
                  color: textPrimary,
                  fontSize: 14,
                ),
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
      icon: Icon(Iconsax.arrow_down_1, size: 18, color: primary),
      style: TextStyle(color: textPrimary, fontSize: 14),
      validator: (value) => value == null ? l10n.errorRequiredField : null,
      decoration: dropdownDecoration,
    );
  }
}
