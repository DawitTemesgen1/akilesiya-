// lib/admin/customize_profile_view_screen.dart

import 'package:amde_haymanot_abalat_guday/core/constants/app_colors.dart';
import 'package:amde_haymanot_abalat_guday/features/admin/data/user_admin_service.dart';
import 'package:amde_haymanot_abalat_guday/shared/widgets/admin_ux_helpers.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

const Color primaryColor = AppColors.primaryColor;
const Color successColor = AppColors.successLight;
const Color dangerColor = AppColors.dangerLight;

// --- Master Configuration (keys remain in English for backend mapping) ---
class ProfileWidgetConfig {
  final String key;
  final String title; // English title as a fallback/key
  final String subtitle;
  ProfileWidgetConfig(
      {required this.key, required this.title, required this.subtitle});
}

final List<ProfileWidgetConfig> allProfileWidgets = [
  ProfileWidgetConfig(
      key: 'christian_name',
      title: 'Christian Name',
      subtitle: 'The user\'s spiritual name.'),
  ProfileWidgetConfig(
      key: 'confession_father',
      title: 'Confession Father',
      subtitle: 'Name of the user\'s spiritual father.'),
  ProfileWidgetConfig(
      key: 'mother_name', title: 'Mother\'s Name', subtitle: ''),
  ProfileWidgetConfig(key: 'gender', title: 'Gender', subtitle: ''),
  ProfileWidgetConfig(key: 'age', title: 'Age', subtitle: ''),
  ProfileWidgetConfig(
      key: 'academic_level',
      title: 'Academic Level',
      subtitle: 'e.g., High School, University'),
  ProfileWidgetConfig(
      key: 'spiritual_class',
      title: 'Spiritual Class',
      subtitle: 'The user\'s current spiritual grade.'),
  ProfileWidgetConfig(
      key: 'kifil',
      title: 'Kifil',
      subtitle: 'The user\'s local group or "Kifil".'),
];

// --- Amharic Translations Map ---
const Map<String, Map<String, String>> _widgetTranslations = {
  'christian_name': {
    'title': 'የክርስትና ስም',
    'subtitle': 'የተጠቃሚው መንፈሳዊ ስም።',
  },
  'confession_father': {
    'title': 'የንስሐ አባት',
    'subtitle': 'የተጠቃሚው የንስሐ አባት ስም።',
  },
  'mother_name': {
    'title': 'የእናት ስም',
    'subtitle': '',
  },
  'gender': {
    'title': 'ጾታ',
    'subtitle': '',
  },
  'age': {
    'title': 'ዕድሜ',
    'subtitle': '',
  },
  'academic_level': {
    'title': 'የትምህርት ደረጃ',
    'subtitle': 'ለምሳሌ፦ ሁለተኛ ደረጃ፣ ዩኒቨርሲቲ',
  },
  'spiritual_class': {
    'title': 'የመንፈሳዊ ትምህርት ክፍል',
    'subtitle': 'የተጠቃሚው የአሁኑ መንፈሳዊ ክፍል።',
  },
  'kifil': {
    'title': 'ክፍል',
    'subtitle': 'የተጠቃሚው የአካባቢ ቡድን ወይም "ክፍል"።',
  },
};

class CustomizeProfileViewScreen extends StatefulWidget {
  final bool embedded;
  const CustomizeProfileViewScreen({super.key, this.embedded = false});

  @override
  State<CustomizeProfileViewScreen> createState() =>
      _CustomizeProfileViewScreenState();
}

class _CustomizeProfileViewScreenState
    extends State<CustomizeProfileViewScreen> {
  bool _isLoading = true;
  bool _isSaving = false;

  Map<String, bool> _visibilitySettings = {};

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    setState(() => _isLoading = true);
    final result = await UserAdminService.getProfileSettings();
    if (result['success'] == true && mounted) {
      setState(() {
        _visibilitySettings = Map<String, bool>.from(result['data']);
        _isLoading = false;
      });
    } else {
      // Production recommendation: Implement robust error handling
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(result['message'] ?? 'ቅንብሮችን መጫን አልተቻለም።'),
          backgroundColor: dangerColor,
        ));
      }
    }
  }

  Future<void> _saveSettings() async {
    setState(() => _isSaving = true);
    final result =
        await UserAdminService.updateProfileSettings(_visibilitySettings);
    if (mounted) {
      final ok = result['success'] == true;
      AdminUxHelpers.showFeedback(
        context,
        message: ok
            ? 'የመገለጫ እይታ ቅንብሮች ተቀምጠዋል።'
            : (result['message']?.toString() ?? 'ስህተት ተፈጥሯል።'),
        isError: !ok,
      );
    }
    setState(() => _isSaving = false);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accent = isDark ? AppColors.darkPrimary : AppColors.primaryColor;
    final onAccent = isDark ? AppColors.darkOnPrimary : AppColors.onPrimary;

    return Scaffold(
      appBar: widget.embedded
          ? null
          : AppBar(
              title: Text('የመገለጫ እይታን አብጅ',
                  style: GoogleFonts.notoSerifEthiopic(
                      fontWeight: FontWeight.w700)),
              actions: [
                IconButton(
                  icon: _isSaving
                      ? SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                              color: accent, strokeWidth: 2.5),
                        )
                      : Icon(Icons.save_rounded, color: accent),
                  onPressed: _isSaving ? null : _saveSettings,
                  tooltip: 'ቅንብሮችን አስቀምጥ',
                )
              ],
            ),
      floatingActionButton: widget.embedded
          ? FloatingActionButton.extended(
              heroTag: 'profile-view-save-fab',
              onPressed: _isSaving ? null : _saveSettings,
              backgroundColor: accent,
              foregroundColor: onAccent,
              icon: _isSaving
                  ? SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                          color: onAccent, strokeWidth: 2),
                    )
                  : const Icon(Icons.save_rounded),
              label: Text(
                'ቅንብሮችን አስቀምጥ',
                style: GoogleFonts.notoSansEthiopic(fontWeight: FontWeight.w700),
              ),
            )
          : null,
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 8.0),
              itemCount: allProfileWidgets.length,
              itemBuilder: (context, index) {
                final widgetConfig = allProfileWidgets[index];
                final translations = _widgetTranslations[widgetConfig.key];
                final isVisible = _visibilitySettings[widgetConfig.key] ?? true;

                return SwitchListTile(
                  title: Text(
                    translations?['title'] ?? widgetConfig.title,
                    style: GoogleFonts.notoSansEthiopic(),
                  ),
                  subtitle: (translations?['subtitle'] ?? widgetConfig.subtitle)
                          .isNotEmpty
                      ? Text(
                          translations?['subtitle'] ?? widgetConfig.subtitle,
                          style: GoogleFonts.notoSansEthiopic(),
                        )
                      : null,
                  value: isVisible,
                  onChanged: (bool value) {
                    setState(() {
                      _visibilitySettings[widgetConfig.key] = value;
                    });
                  },
                );
              },
            ),
    );
  }
}
