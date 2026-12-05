// lib/admin/create_member_screen.dart

import 'package:amde_haymanot_abalat_guday/core/constants/app_colors.dart';
import 'package:amde_haymanot_abalat_guday/shared/models/etcalendar.dart';
import 'package:amde_haymanot_abalat_guday/features/admin/data/governance_service.dart';
import 'package:amde_haymanot_abalat_guday/features/admin/data/user_admin_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

class CreateMemberScreen extends StatefulWidget {
  const CreateMemberScreen({super.key});

  @override
  State<CreateMemberScreen> createState() => _CreateMemberScreenState();
}

class _CreateMemberScreenState extends State<CreateMemberScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _isSubmitting = false;

  // Section 1: Personal & Contact (ክፍል ፩)
  final _titleMaeregController = TextEditingController();
  final _fullNameController = TextEditingController();
  String? _gender;
  final _nationalityController = TextEditingController(text: 'ኢትዮጵያዊ');
  final _dobController = TextEditingController();
  EthiopianDate? _selectedDob;
  final _christianNameController = TextEditingController();

  // Phones (ስልክ ቁጥር — ሁለት)
  final _phoneController = TextEditingController();
  final _phone2Controller = TextEditingController();

  // Residential Address (የመኖሪያ አድራሻ)
  final _ketemaController = TextEditingController();
  final _seferController = TextEditingController();
  final _yebetKutirController = TextEditingController();

  final _telegramController = TextEditingController();

  // Emergency Contact (የአደጋ ጊዜ ተጠሪ)
  final _emergencyNameController = TextEditingController();
  final _emergencyPhoneController = TextEditingController();
  final _emergencyRelationController = TextEditingController();

  // Section 2: Spiritual, Education & Service (ክፍል ፪)
  String? _membershipType;
  final _tiwlidController = TextEditingController();

  // Confession Father (የንስሐ አባት)
  final _confessionFatherNameController = TextEditingController();
  final _confessionFatherPhoneController = TextEditingController();
  final _confessionFatherDebirController = TextEditingController();

  // Education (የትምህርት ደረጃ — መንፈሳዊ እና ዓለማዊ)
  final _spiritualEducationController = TextEditingController();
  final _academicLevelController = TextEditingController();
  final _abinetEducationController = TextEditingController();

  final _startYearController = TextEditingController();

  // Service Departments (የአገልግሎት ክፍል)
  String? _selectedDepartment;
  final _subDepartmentController = TextEditingController();
  String? _desiredServiceDepartment;

  // Goals & Talents
  final _futureGoalController = TextEditingController();
  final _talentController = TextEditingController();

  // Optional Initial Password (blank = auto-generate)
  final _passwordController = TextEditingController();

  static const List<String> _membershipTypes = [
    'ደቂቃን',
    'ሕፃናት',
    'ታዳጊ',
    'ወጣት',
    'ጎልማሳ',
    'ቅድመ ጊቢ ጉባኤ',
    'የአጥቢያ ወጣቶች',
    'መደበኛ አባል',
    'ተባባሪ አባል',
  ];

  static const List<String> _departments = [
    'ትምህርት ክፍል',
    'አባላት ጉዳይ ክፍል',
    'መዝሙር ክፍል',
    'ቤተ-መጽሐፍት ክፍል',
    'ግንኙነት ክፍል',
    'ቁጥጥር ክፍል',
    'ኪነ-ጥበብ ክፍል',
    'ንብረት ክፍል',
    'ልማት ክፍል',
    'ሒሳብ ክፍል',
    'መባና መስተንግዶ ክፍል',
    'ጽ/ቤት',
    'ሌላ',
  ];

  @override
  void dispose() {
    _titleMaeregController.dispose();
    _fullNameController.dispose();
    _nationalityController.dispose();
    _dobController.dispose();
    _christianNameController.dispose();
    _phoneController.dispose();
    _phone2Controller.dispose();
    _ketemaController.dispose();
    _seferController.dispose();
    _yebetKutirController.dispose();
    _telegramController.dispose();
    _emergencyNameController.dispose();
    _emergencyPhoneController.dispose();
    _emergencyRelationController.dispose();
    _tiwlidController.dispose();
    _confessionFatherNameController.dispose();
    _confessionFatherPhoneController.dispose();
    _confessionFatherDebirController.dispose();
    _spiritualEducationController.dispose();
    _academicLevelController.dispose();
    _abinetEducationController.dispose();
    _startYearController.dispose();
    _subDepartmentController.dispose();
    _futureGoalController.dispose();
    _talentController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _resetForm() {
    _formKey.currentState?.reset();
    _titleMaeregController.clear();
    _fullNameController.clear();
    _nationalityController.text = 'ኢትዮጵያዊ';
    _dobController.clear();
    _christianNameController.clear();
    _phoneController.clear();
    _phone2Controller.clear();
    _ketemaController.clear();
    _seferController.clear();
    _yebetKutirController.clear();
    _telegramController.clear();
    _emergencyNameController.clear();
    _emergencyPhoneController.clear();
    _emergencyRelationController.clear();
    _tiwlidController.clear();
    _confessionFatherNameController.clear();
    _confessionFatherPhoneController.clear();
    _confessionFatherDebirController.clear();
    _spiritualEducationController.clear();
    _academicLevelController.clear();
    _abinetEducationController.clear();
    _startYearController.clear();
    _subDepartmentController.clear();
    _futureGoalController.clear();
    _talentController.clear();
    _passwordController.clear();
    setState(() {
      _gender = null;
      _selectedDob = null;
      _membershipType = null;
      _selectedDepartment = null;
      _desiredServiceDepartment = null;
    });
  }

  Future<void> _pickEthiopianDob() async {
    final picked = await showDialog<EthiopianDate>(
      context: context,
      builder: (_) => EthiopianDatePickerDialog(
        initialDate: _selectedDob ?? EthiopianDate.now(),
      ),
    );
    if (picked != null && mounted) {
      setState(() {
        _selectedDob = picked;
        _dobController.text = picked.toString();
      });
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);

    final String? isoDob =
        _selectedDob?.toGregorian().toIso8601String().split('T').first;

    final payload = <String, dynamic>{
      'title_maereg': _titleMaeregController.text.trim(),
      'full_name': _fullNameController.text.trim(),
      'gender': _gender,
      'nationality': _nationalityController.text.trim(),
      'membership_type': _membershipType,
      'dob': isoDob,
      'christian_name': _christianNameController.text.trim(),
      'phone_number': _phoneController.text.trim(),
      'phone_number_2': _phone2Controller.text.trim(),
      'address_ketema': _ketemaController.text.trim(),
      'address_sefer': _seferController.text.trim(),
      'address_yebet_kutir': _yebetKutirController.text.trim(),
      'telegram_username': _telegramController.text.trim(),
      'emergency_contact_name': _emergencyNameController.text.trim(),
      'emergency_contact_phone': _emergencyPhoneController.text.trim(),
      'emergency_contact_relation': _emergencyRelationController.text.trim(),
      'tiwlid': _tiwlidController.text.trim(),
      'confession_father_name': _confessionFatherNameController.text.trim(),
      'confession_father_phone': _confessionFatherPhoneController.text.trim(),
      'confession_father_debir': _confessionFatherDebirController.text.trim(),
      'spiritual_education_level': _spiritualEducationController.text.trim(),
      'academic_level': _academicLevelController.text.trim(),
      'abinet_education': _abinetEducationController.text.trim(),
      'sunday_school_start_year': _startYearController.text.trim(),
      'kifil': _selectedDepartment,
      'sub_department': _subDepartmentController.text.trim(),
      'service_assignment': _selectedDepartment,
      'desired_service_department': _desiredServiceDepartment,
      'future_goal': _futureGoalController.text.trim(),
      'talent': _talentController.text.trim(),
      if (_passwordController.text.trim().isNotEmpty)
        'password': _passwordController.text.trim(),
    };

    final result = await UserAdminService.createMemberAccount(payload);

    if (!mounted) return;
    setState(() => _isSubmitting = false);

    if (result['success'] == true && result['data'] != null) {
      final data = result['data'] as Map<String, dynamic>;
      // Notify ዋና ጸሐፊ via the Approval Engine for official membership sign-off
      GovernanceService.createApprovalRequest(
        requestType: 'NEW_MEMBER',
        title: 'አዲስ አባል ምዝገባ፦ ${data['full_name'] ?? _fullNameController.text}',
        description:
            'መለያ ቁጥር፦ ${data['member_id'] ?? ''} • ምድብ፦ ${_membershipType ?? 'ያልተጠቀሰ'}',
        targetEntityType: 'user',
        targetEntityId: data['id']?.toString(),
        payload: {
          'member_id': data['member_id'],
          'full_name': data['full_name'] ?? _fullNameController.text,
          'stage_group': _membershipType,
        },
      );
      await _showCredentialsDialog(
        fullName: data['full_name']?.toString() ?? _fullNameController.text,
        memberId: data['member_id']?.toString() ?? '',
        initialPassword: data['initial_password']?.toString() ?? '',
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result['message']?.toString() ??
              'Failed to create member account.'),
          backgroundColor: AppColors.errorColor,
        ),
      );
    }
  }

  Future<void> _showCredentialsDialog({
    required String fullName,
    required String memberId,
    required String initialPassword,
  }) async {
    final slipText =
        'Akilesiya Member Login\nName: $fullName\nMember ID: $memberId\nPassword: $initialPassword';

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        final isDark = Theme.of(ctx).brightness == Brightness.dark;
        final surface = isDark ? AppColors.darkSurface : AppColors.surfaceColor;
        final textPrimary =
            isDark ? AppColors.textDarkPrimary : AppColors.textPrimary;
        final textSecondary =
            isDark ? AppColors.textDarkSecondary : AppColors.textSecondary;
        final primary = isDark ? AppColors.darkPrimary : AppColors.primaryColor;

        return AlertDialog(
          backgroundColor: surface,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Row(
            children: [
              const Icon(Icons.check_circle,
                  color: AppColors.successColor, size: 24),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'አባሉ በተሳካ ሁኔታ ተመዝግቧል',
                  style: GoogleFonts.notoSansEthiopic(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: textPrimary,
                  ),
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'የሚከተለውን መለያ ቁጥር እና የይለፍ ቃል ለአባሉ ያጋሩ፦',
                style: GoogleFonts.notoSansEthiopic(
                  fontSize: 13,
                  color: textSecondary,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: isDark
                      ? AppColors.darkBackground
                      : AppColors.backgroundColor,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isDark
                        ? AppColors.borderDark
                        : AppColors.borderLight,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _credentialRow(
                        'ስም / Name', fullName, textSecondary, textPrimary),
                    const Divider(height: 18),
                    _credentialRow(
                        'መለያ ቁጥር / Member ID', memberId, textSecondary, primary,
                        highlight: true),
                    const Divider(height: 18),
                    _credentialRow('የይለፍ ቃል / Password', initialPassword,
                        textSecondary, textPrimary,
                        highlight: true),
                  ],
                ),
              ),
            ],
          ),
          actions: [
            TextButton.icon(
              onPressed: () {
                Clipboard.setData(ClipboardData(text: slipText));
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Credentials copied to clipboard!'),
                    backgroundColor: AppColors.successColor,
                  ),
                );
              },
              icon: const Icon(Icons.copy_rounded, size: 18),
              label: const Text('Copy'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(ctx).pop();
                _resetForm();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryColor,
                foregroundColor: Colors.white,
                elevation: 0,
              ),
              child: Text(
                'ሌላ አባል መዝግብ',
                style: GoogleFonts.notoSansEthiopic(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _credentialRow(
    String label,
    String value,
    Color labelColor,
    Color valueColor, {
    bool highlight = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.notoSansEthiopic(fontSize: 11, color: labelColor),
        ),
        const SizedBox(height: 2),
        SelectableText(
          value,
          style: GoogleFonts.poppins(
            fontSize: highlight ? 16 : 14,
            fontWeight: highlight ? FontWeight.w700 : FontWeight.w600,
            color: valueColor,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor =
        isDark ? AppColors.darkBackground : AppColors.backgroundColor;
    final surfaceColor =
        isDark ? AppColors.darkSurface : AppColors.surfaceColor;
    final borderColor = isDark ? AppColors.borderDark : AppColors.borderLight;
    final primary = isDark ? AppColors.darkPrimary : AppColors.primaryColor;
    final buttonBg =
        isDark ? AppColors.darkPrimaryButton : AppColors.primaryColor;
    final textPrimary =
        isDark ? AppColors.textDarkPrimary : AppColors.textPrimary;
    final textSecondary =
        isDark ? AppColors.textDarkSecondary : AppColors.textSecondary;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: isDark ? AppColors.darkSurface : AppColors.primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
        title: Text(
          'አዲስ አባል መመዝገቢያ',
          style: GoogleFonts.notoSansEthiopic(
            fontWeight: FontWeight.w600,
            fontSize: 18,
          ),
        ),
      ),
      body: Form(
        key: _formKey,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                // Auto-ID notice banner
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: isDark
                        ? AppColors.darkSurface
                        : AppColors.primaryTint,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: primary.withValues(alpha: 0.25),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.badge_outlined, color: primary, size: 22),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'የአባል መለያ ቁጥር (ለምሳሌ AMDE/0001/19) በሲስተሙ በራስ-ሰር ይፈጠራል። ከተመዘገበ በኋላ መለያ ቁጥሩን እና የይለፍ ቃሉን ለአባሉ ያጋሩ።',
                          style: GoogleFonts.notoSansEthiopic(
                            fontSize: 12.5,
                            color: textPrimary,
                            height: 1.45,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // SECTION 1: Personal & Contact
                _buildSectionCard(
                  surfaceColor: surfaceColor,
                  borderColor: borderColor,
                  accentColor: AppColors.accentColor,
                  title: 'ክፍል ፩፦ የግል እና የመገኛ አድራሻ መረጃ',
                  subtitle: 'Personal, Contact & Emergency Information',
                  textPrimary: textPrimary,
                  textSecondary: textSecondary,
                  children: [
                    _buildTextField(
                      controller: _titleMaeregController,
                      label: 'ማዕረግ (ለምሳሌ፡ ዲያቆን፣ ቀሲስ፣ አቶ፣ ወ/ሮ...)',
                      icon: Icons.workspace_premium_outlined,
                    ),
                    const SizedBox(height: 14),
                    _buildTextField(
                      controller: _fullNameController,
                      label: 'ስም እስከ አያት *',
                      icon: Icons.person_outline_rounded,
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'እባክዎ ሙሉ ስም ያስገቡ'
                          : null,
                    ),
                    const SizedBox(height: 14),
                    DropdownButtonFormField<String>(
                      initialValue: _gender,
                      isExpanded: true,
                      decoration: _inputDecoration('ጾታ', Icons.group_outlined),
                      items: const [
                        DropdownMenuItem(
                          value: 'ወንድ',
                          child: Text('ወንድ', overflow: TextOverflow.ellipsis),
                        ),
                        DropdownMenuItem(
                          value: 'ሴት',
                          child: Text('ሴት', overflow: TextOverflow.ellipsis),
                        ),
                      ],
                      onChanged: (v) => setState(() => _gender = v),
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _dobController,
                      readOnly: true,
                      onTap: _pickEthiopianDob,
                      decoration: _inputDecoration(
                        'የተወለደበት ቀን (በኢትዮጵያ ዘመን አቆጣጠር)',
                        Icons.calendar_month_outlined,
                      ),
                    ),
                    const SizedBox(height: 14),
                    _buildTextField(
                      controller: _christianNameController,
                      label: 'የክርስትና ስም',
                      icon: Icons.favorite_outline_rounded,
                    ),
                    const SizedBox(height: 14),
                    _buildTextField(
                      controller: _nationalityController,
                      label: 'ዜግነት (Nationality)',
                      icon: Icons.public_rounded,
                    ),
                    const SizedBox(height: 14),
                    _buildSubGroupBox(
                      isDark: isDark,
                      borderColor: borderColor,
                      title: 'ስልክ ቁጥር (Phone Numbers)',
                      icon: Icons.phone_outlined,
                      primary: primary,
                      textPrimary: textPrimary,
                      children: [
                        _buildTextField(
                          controller: _phoneController,
                          label: '1. ዋና ስልክ ቁጥር (Primary Phone)',
                          icon: Icons.phone_outlined,
                          keyboardType: TextInputType.phone,
                        ),
                        const SizedBox(height: 12),
                        _buildTextField(
                          controller: _phone2Controller,
                          label: '2. ሁለተኛ ስልክ ቁጥር (Secondary Phone)',
                          icon: Icons.add_call,
                          keyboardType: TextInputType.phone,
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    _buildTextField(
                      controller: _telegramController,
                      label: 'ቴሌግራም ዩዘርኔም (@username)',
                      icon: Icons.send_outlined,
                    ),
                    const SizedBox(height: 14),
                    _buildSubGroupBox(
                      isDark: isDark,
                      borderColor: borderColor,
                      title: 'የመኖሪያ አድራሻ (Residential Address)',
                      icon: Icons.location_on_outlined,
                      primary: primary,
                      textPrimary: textPrimary,
                      children: [
                        _buildTextField(
                          controller: _ketemaController,
                          label: '1. ከተማ (Ketema)',
                          icon: Icons.location_city_rounded,
                        ),
                        const SizedBox(height: 12),
                        _buildTextField(
                          controller: _seferController,
                          label: '2. ሰፈር (Sefer)',
                          icon: Icons.map_outlined,
                        ),
                        const SizedBox(height: 12),
                        _buildTextField(
                          controller: _yebetKutirController,
                          label: '3. የቤት ቁጥር (Yebet Kutir)',
                          icon: Icons.home_outlined,
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    _buildSubGroupBox(
                      isDark: isDark,
                      borderColor: borderColor,
                      title: 'የአደጋ ጊዜ ተጠሪ (Emergency Contact)',
                      icon: Icons.health_and_safety_outlined,
                      primary: primary,
                      textPrimary: textPrimary,
                      children: [
                        _buildTextField(
                          controller: _emergencyNameController,
                          label: '1. ስም (Full Name)',
                          icon: Icons.person_outline_rounded,
                        ),
                        const SizedBox(height: 12),
                        _buildTextField(
                          controller: _emergencyPhoneController,
                          label: '2. ስልክ ቁጥር (Phone Number)',
                          icon: Icons.phone_forwarded_outlined,
                          keyboardType: TextInputType.phone,
                        ),
                        const SizedBox(height: 12),
                        _buildTextField(
                          controller: _emergencyRelationController,
                          label: '3. ዝምድና (Relationship)',
                          icon: Icons.groups_outlined,
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // SECTION 2: Spiritual, Education & Service
                _buildSectionCard(
                  surfaceColor: surfaceColor,
                  borderColor: borderColor,
                  accentColor: primary,
                  title: 'ክፍል ፪፦ መንፈሳዊ፣ ትምህርት እና አገልግሎት መረጃ',
                  subtitle: 'Spiritual, Education, Service & Goals',
                  textPrimary: textPrimary,
                  textSecondary: textSecondary,
                  children: [
                    DropdownButtonFormField<String>(
                      initialValue: _membershipType,
                      isExpanded: true,
                      decoration: _inputDecoration(
                          'የአባልነት አይነት', Icons.verified_user_outlined),
                      items: _membershipTypes
                          .map((m) => DropdownMenuItem(
                              value: m,
                              child: Text(m, overflow: TextOverflow.ellipsis)))
                          .toList(),
                      onChanged: (v) => setState(() => _membershipType = v),
                    ),
                    const SizedBox(height: 14),
                    _buildTextField(
                      controller: _tiwlidController,
                      label: 'ትውልድ',
                      icon: Icons.groups_outlined,
                    ),
                    const SizedBox(height: 14),
                    _buildTextField(
                      controller: _startYearController,
                      label: 'ሰንበት ትምህርት ቤት የጀመሩበት ጊዜ (ዓ.ም)',
                      icon: Icons.calendar_today_rounded,
                    ),
                    const SizedBox(height: 14),
                    _buildSubGroupBox(
                      isDark: isDark,
                      borderColor: borderColor,
                      title: 'የንስሐ አባት መረጃ (Confession Father)',
                      icon: Icons.how_to_reg_outlined,
                      primary: primary,
                      textPrimary: textPrimary,
                      children: [
                        _buildTextField(
                          controller: _confessionFatherNameController,
                          label: '1. የንስሐ አባት ስም (Name)',
                          icon: Icons.person_pin_outlined,
                        ),
                        const SizedBox(height: 12),
                        _buildTextField(
                          controller: _confessionFatherPhoneController,
                          label: '2. ስልክ ቁጥር (Phone Number)',
                          icon: Icons.phone_in_talk_outlined,
                          keyboardType: TextInputType.phone,
                        ),
                        const SizedBox(height: 12),
                        _buildTextField(
                          controller: _confessionFatherDebirController,
                          label: '3. ደብር (Debir)',
                          icon: Icons.church_outlined,
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    _buildSubGroupBox(
                      isDark: isDark,
                      borderColor: borderColor,
                      title: 'የትምህርት ደረጃ (Education Level)',
                      icon: Icons.menu_book_rounded,
                      primary: primary,
                      textPrimary: textPrimary,
                      children: [
                        _buildTextField(
                          controller: _spiritualEducationController,
                          label: '1. መንፈሳዊ ትምህርት ደረጃ (Spiritual)',
                          icon: Icons.auto_stories_outlined,
                        ),
                        const SizedBox(height: 12),
                        _buildTextField(
                          controller: _academicLevelController,
                          label: '2. ዓለማዊ ትምህርት ደረጃ (Secular)',
                          icon: Icons.school_outlined,
                        ),
                        const SizedBox(height: 12),
                        _buildTextField(
                          controller: _abinetEducationController,
                          label: '3. የአብነት ትምህርት (Abinet Education)',
                          icon: Icons.history_edu_outlined,
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    _buildSubGroupBox(
                      isDark: isDark,
                      borderColor: borderColor,
                      title: 'የአገልግሎት ክፍል',
                      icon: Icons.grid_view_rounded,
                      primary: primary,
                      textPrimary: textPrimary,
                      children: [
                        DropdownButtonFormField<String>(
                          initialValue: _selectedDepartment,
                          isExpanded: true,
                          decoration: _inputDecoration(
                              '1. የሚያገለግሉበት ክፍል',
                              Icons.grid_view_rounded),
                          items: _departments
                              .map((d) => DropdownMenuItem(
                                  value: d,
                                  child:
                                      Text(d, overflow: TextOverflow.ellipsis)))
                              .toList(),
                          onChanged: (v) =>
                              setState(() => _selectedDepartment = v),
                        ),
                        const SizedBox(height: 12),
                        _buildTextField(
                          controller: _subDepartmentController,
                          label: '2. ንዑስ የሆኑበት ክፍል',
                          icon: Icons.account_tree_outlined,
                        ),
                        const SizedBox(height: 12),
                        DropdownButtonFormField<String>(
                          initialValue: _desiredServiceDepartment,
                          isExpanded: true,
                          decoration: _inputDecoration(
                              '3. ሊያገለግሉበት የሚፈልጉት ክፍል',
                              Icons.star_outline_rounded),
                          items: _departments
                              .map((d) => DropdownMenuItem(
                                  value: d,
                                  child:
                                      Text(d, overflow: TextOverflow.ellipsis)))
                              .toList(),
                          onChanged: (v) =>
                              setState(() => _desiredServiceDepartment = v),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    _buildTextField(
                      controller: _talentController,
                      label: 'ተሰጥኦ',
                      icon: Icons.auto_awesome_outlined,
                      maxLines: 2,
                    ),
                    const SizedBox(height: 14),
                    _buildTextField(
                      controller: _futureGoalController,
                      label: 'የወደፊት አላማ',
                      icon: Icons.flag_outlined,
                      maxLines: 2,
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Optional Password Override
                _buildSectionCard(
                  surfaceColor: surfaceColor,
                  borderColor: borderColor,
                  accentColor: AppColors.accentColor,
                  title: 'የመለያ ደህንነት (አማራጭ)',
                  subtitle: 'Leave blank to auto-generate an initial password',
                  textPrimary: textPrimary,
                  textSecondary: textSecondary,
                  children: [
                    _buildTextField(
                      controller: _passwordController,
                      label: 'መጀመሪያ የይለፍ ቃል (ባዶ ከተተወ በራስ-ሰር ይፈጠራል)',
                      icon: Icons.lock_outline_rounded,
                      validator: (v) {
                        if (v != null &&
                            v.trim().isNotEmpty &&
                            v.trim().length < 6) {
                          return 'የይለፍ ቃል ቢያንስ 6 ፊደላት መሆን አለበት';
                        }
                        return null;
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // Submit CTA
                SizedBox(
                  height: 52,
                  child: ElevatedButton.icon(
                    onPressed: _isSubmitting ? null : _submit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: buttonBg,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    icon: _isSubmitting
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.person_add_alt_1_rounded, size: 20),
                    label: Text(
                      _isSubmitting
                          ? 'በመመዝገብ ላይ...'
                          : 'አባሉን መዝግብ እና መለያ ፍጠር',
                      style: GoogleFonts.notoSansEthiopic(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionCard({
    required Color surfaceColor,
    required Color borderColor,
    required Color accentColor,
    required String title,
    required String subtitle,
    required Color textPrimary,
    required Color textSecondary,
    required List<Widget> children,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 4,
                height: 22,
                decoration: BoxDecoration(
                  color: accentColor,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: GoogleFonts.notoSansEthiopic(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: textPrimary,
                      ),
                    ),
                    Text(
                      subtitle,
                      style: GoogleFonts.poppins(
                        fontSize: 11.5,
                        color: textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          ...children,
        ],
      ),
    );
  }

  Widget _buildSubGroupBox({
    required bool isDark,
    required Color borderColor,
    required String title,
    required IconData icon,
    required Color primary,
    required Color textPrimary,
    required List<Widget> children,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkBackground : AppColors.backgroundColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: primary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: GoogleFonts.notoSansEthiopic(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: textPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    );
  }

  InputDecoration _inputDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      labelStyle: GoogleFonts.notoSansEthiopic(fontSize: 13.5),
      prefixIcon: Icon(icon, size: 20),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType? keyboardType,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      validator: validator,
      decoration: _inputDecoration(label, icon),
    );
  }
}
