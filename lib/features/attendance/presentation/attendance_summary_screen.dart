// lib/features/attendance/presentation/attendance_summary_screen.dart

import 'package:amde_haymanot_abalat_guday/core/constants/app_colors.dart';
import 'package:amde_haymanot_abalat_guday/core/providers/profile_config_provider.dart';
import 'package:amde_haymanot_abalat_guday/core/providers/theme_provider.dart';
import 'package:amde_haymanot_abalat_guday/features/attendance/data/attendance_service.dart';
import 'package:amde_haymanot_abalat_guday/features/attendance/presentation/attendance_detail.dart';
import 'package:amde_haymanot_abalat_guday/l10n/app_localizations.dart';
import 'package:amde_haymanot_abalat_guday/shared/models/etcalendar.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

enum Session { morning, afternoon }

enum AttendanceType { learning, hymnLearning, awudemihiret, special }

// A simple class to hold a range of EthiopianDate objects
class EthiopianDateRange {
  final EthiopianDate start;
  final EthiopianDate end;
  EthiopianDateRange({required this.start, required this.end});
}

class AttendanceSummaryScreen extends StatefulWidget {
  const AttendanceSummaryScreen({super.key});

  @override
  State<AttendanceSummaryScreen> createState() =>
      _AttendanceSummaryScreenState();
}

class _AttendanceSummaryScreenState extends State<AttendanceSummaryScreen> {
  // State for Filters - NOW USES ETHIOPIAN DATE
  late EthiopianDateRange _selectedDateRange;
  String _selectedPreset = 'This Week'; // Key remains in English for logic
  AttendanceType? _selectedAttendanceType;
  Session? _selectedSession;
  dynamic _dynamicFilterField;
  int? _selectedDynamicOptionId;

  Future<Map<String, dynamic>>? _summaryFuture;

  // Translation map for presets
  final Map<String, String> _presetTranslations = {
    'Today': 'ዛሬ',
    'This Week': 'በዚህ ሳምንት',
    'This Month': 'በዚህ ወር',
    'This Year': 'በዚህ ዓመት',
    'Custom': 'ብጁ ቀን',
  };

  String _attendanceTypeLabel(AttendanceType type) {
    switch (type) {
      case AttendanceType.learning:
        return 'ትምህርት';
      case AttendanceType.hymnLearning:
        return 'መዝሙር';
      case AttendanceType.awudemihiret:
        return 'ዓውደ ምሕረት';
      case AttendanceType.special:
        return 'ልዩ ፕሮግራም';
    }
  }

  String _sessionLabel(Session session) {
    switch (session) {
      case Session.morning:
        return 'ጠዋት';
      case Session.afternoon:
        return 'ከሰዓት';
    }
  }

  @override
  void initState() {
    super.initState();
    _setDateRangePreset('This Week');
    WidgetsBinding.instance.addPostFrameCallback((_) => _fetchSummary());
  }

  void _fetchSummary() {
    setState(() {
      _summaryFuture = AttendanceService.getDetailedAttendanceSummary(
        startDate: _selectedDateRange.start.toDatabaseString(),
        endDate: _selectedDateRange.end.toDatabaseString(),
        attendanceType: _selectedAttendanceType?.name,
        session: _selectedSession?.name,
        dynamicFilterFieldId: _dynamicFilterField?['id'],
        dynamicFilterOptionId: _selectedDynamicOptionId,
      );
    });
  }

  void _setDateRangePreset(String preset) {
    final etNow = EthiopianDate.now();
    EthiopianDate etStart;
    EthiopianDate etEnd = etNow;

    switch (preset) {
      case 'Today':
        etStart = etNow;
        break;
      case 'This Week':
        final int gregorianWeekday =
            etNow.toGregorian().weekday; // Sunday=7, Monday=1
        final int daysToSubtract =
            gregorianWeekday == 7 ? 0 : gregorianWeekday; // Sunday start
        etStart = EthiopianDate.fromGregorian(
          etNow.toGregorian().subtract(Duration(days: daysToSubtract)),
        );
        break;
      case 'This Month':
        etStart = EthiopianDate(year: etNow.year, month: etNow.month, day: 1);
        break;
      case 'This Year':
        etStart = EthiopianDate(year: etNow.year, month: 1, day: 1);
        break;
      default:
        return;
    }

    setState(() {
      _selectedDateRange = EthiopianDateRange(start: etStart, end: etEnd);
      _selectedPreset = preset;
    });
  }

  Future<void> _selectCustomDateRange() async {
    final startDate = await showDialog<EthiopianDate>(
      context: context,
      builder: (context) =>
          EthiopianDatePickerDialog(initialDate: _selectedDateRange.start),
    );
    if (startDate == null || !mounted) return;

    final endDate = await showDialog<EthiopianDate>(
      context: context,
      builder: (context) =>
          EthiopianDatePickerDialog(initialDate: _selectedDateRange.end),
    );
    if (endDate == null || !mounted) return;

    setState(() {
      _selectedDateRange = EthiopianDateRange(start: startDate, end: endDate);
      _selectedPreset = 'Custom';
    });
  }

  InputDecoration _dropdownDecoration({
    required String label,
    required bool isDark,
    required Color textPrimary,
    required Color textSecondary,
    required Color border,
    required Color accent,
  }) {
    return InputDecoration(
      labelText: label,
      labelStyle: GoogleFonts.notoSansEthiopic(
        fontSize: 12.5,
        color: textSecondary,
      ),
      filled: true,
      fillColor: isDark ? AppColors.darkSurface2 : AppColors.backgroundColor,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: accent, width: 1.4),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.watch<ThemeProvider>().isDarkMode(context);
    final bg = isDark ? AppColors.darkBackground : AppColors.backgroundColor;
    final cardBg = isDark ? AppColors.darkSurface : AppColors.surfaceColor;
    final border = isDark ? AppColors.darkBorder : AppColors.borderColor;
    final accent = isDark ? AppColors.darkPrimary : AppColors.primaryColor;
    final onAccent = isDark ? AppColors.darkOnPrimary : AppColors.onPrimary;
    final textPrimary =
        isDark ? AppColors.textDarkPrimary : AppColors.textPrimary;
    final textSecondary =
        isDark ? AppColors.textDarkSecondary : AppColors.textSecondary;
    final danger = isDark ? AppColors.dangerDark : AppColors.dangerLight;

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        title: Text(
          'የመገኘት ሪፖርት',
          style: GoogleFonts.notoSerifEthiopic(
            fontWeight: FontWeight.w700,
            fontSize: 19,
            color: textPrimary,
          ),
        ),
        backgroundColor: bg,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: textPrimary),
        actions: [
          IconButton(
            tooltip: 'አድስ',
            onPressed: _fetchSummary,
            icon: Icon(Icons.refresh_rounded, color: textPrimary),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Divider(height: 1, thickness: 1, color: border),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 760),
                child: _buildFilterCard(
                  isDark: isDark,
                  cardBg: cardBg,
                  border: border,
                  accent: accent,
                  onAccent: onAccent,
                  textPrimary: textPrimary,
                  textSecondary: textSecondary,
                ),
              ),
            ),
          ),
          Expanded(
            child: FutureBuilder<Map<String, dynamic>>(
              future: _summaryFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(
                    child: CircularProgressIndicator(color: accent),
                  );
                }
                if (snapshot.hasError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.error_outline_rounded,
                            size: 40,
                            color: danger,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'ስህተት: ${snapshot.error}',
                            textAlign: TextAlign.center,
                            style: GoogleFonts.notoSansEthiopic(
                              fontSize: 13.5,
                              color: danger,
                            ),
                          ),
                          const SizedBox(height: 16),
                          FilledButton.icon(
                            onPressed: _fetchSummary,
                            icon: const Icon(Icons.refresh_rounded, size: 18),
                            label: Text(
                              'እንደገና ሞክር',
                              style: GoogleFonts.notoSansEthiopic(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            style: FilledButton.styleFrom(
                              backgroundColor: accent,
                              foregroundColor: onAccent,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }
                final summaryData = snapshot.data ?? {};
                final overallStats =
                    summaryData['overall_stats'] as Map<String, dynamic>? ?? {};
                final studentStats = List<Map<String, dynamic>>.from(
                  summaryData['student_stats'] ?? [],
                );

                if (studentStats.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.event_busy_rounded,
                            size: 44,
                            color: textSecondary,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'ለተመረጡት ማጣሪያዎች ምንም መዝገብ አልተገኘም።',
                            textAlign: TextAlign.center,
                            style: GoogleFonts.notoSansEthiopic(
                              fontSize: 14,
                              color: textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                return SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 760),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildOverallStatsGrid(
                            overallStats,
                            isDark: isDark,
                            cardBg: cardBg,
                            border: border,
                          ),
                          const SizedBox(height: 24),
                          Row(
                            children: [
                              Text(
                                'የተማሪዎች ዝርዝር',
                                style: GoogleFonts.notoSerifEthiopic(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 17,
                                  color: textPrimary,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 9,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: accent.withValues(
                                    alpha: isDark ? 0.16 : 0.10,
                                  ),
                                  borderRadius: BorderRadius.circular(999),
                                  border: Border.all(
                                    color: accent.withValues(alpha: 0.25),
                                  ),
                                ),
                                child: Text(
                                  '${studentStats.length}',
                                  style: GoogleFonts.notoSansEthiopic(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: accent,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          _buildStudentDataTable(
                            studentStats,
                            isDark: isDark,
                            cardBg: cardBg,
                            border: border,
                            accent: accent,
                            textPrimary: textPrimary,
                            textSecondary: textSecondary,
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterCard({
    required bool isDark,
    required Color cardBg,
    required Color border,
    required Color accent,
    required Color onAccent,
    required Color textPrimary,
    required Color textSecondary,
  }) {
    final profileConfig = context.watch<ProfileConfigProvider>();
    final filterableFields = profileConfig.customFields
        .where((f) => f['type'] == 'DROPDOWN')
        .toList();

    return Container(
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: border),
      ),
      clipBehavior: Clip.antiAlias,
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          title: Text(
            'ማጣሪያዎች',
            style: GoogleFonts.notoSansEthiopic(
              fontWeight: FontWeight.w600,
              fontSize: 14.5,
              color: textPrimary,
            ),
          ),
          subtitle: Text(
            _selectedPreset == 'Custom'
                ? '${_selectedDateRange.start} - ${_selectedDateRange.end}'
                : (_presetTranslations[_selectedPreset] ?? _selectedPreset),
            style: GoogleFonts.notoSansEthiopic(
              fontSize: 12,
              color: textSecondary,
            ),
          ),
          leading: Icon(Icons.tune_rounded, color: accent, size: 22),
          initiallyExpanded: false,
          backgroundColor: cardBg,
          collapsedBackgroundColor: cardBg,
          collapsedIconColor: textSecondary,
          iconColor: accent,
          children: [
            Divider(height: 1, thickness: 1, color: border),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildDatePresetChips(
                    isDark: isDark,
                    border: border,
                    accent: accent,
                    onAccent: onAccent,
                    textPrimary: textPrimary,
                    textSecondary: textSecondary,
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<AttendanceType?>(
                          initialValue: _selectedAttendanceType,
                          isExpanded: true,
                          decoration: _dropdownDecoration(
                            label: 'ዓይነት',
                            isDark: isDark,
                            textPrimary: textPrimary,
                            textSecondary: textSecondary,
                            border: border,
                            accent: accent,
                          ),
                          style: GoogleFonts.notoSansEthiopic(
                            fontSize: 13,
                            color: textPrimary,
                          ),
                          dropdownColor: cardBg,
                          items: [
                            DropdownMenuItem<AttendanceType?>(
                              value: null,
                              child: Text(
                                'ሁሉም ዓይነቶች',
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.notoSansEthiopic(
                                  fontSize: 13,
                                  color: textPrimary,
                                ),
                              ),
                            ),
                            ...AttendanceType.values.map(
                              (type) => DropdownMenuItem(
                                value: type,
                                child: Text(
                                  _attendanceTypeLabel(type),
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.notoSansEthiopic(
                                    fontSize: 13,
                                    color: textPrimary,
                                  ),
                                ),
                              ),
                            ),
                          ],
                          onChanged: (val) =>
                              setState(() => _selectedAttendanceType = val),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: DropdownButtonFormField<Session?>(
                          initialValue: _selectedSession,
                          isExpanded: true,
                          decoration: _dropdownDecoration(
                            label: 'ክፍለ ጊዜ',
                            isDark: isDark,
                            textPrimary: textPrimary,
                            textSecondary: textSecondary,
                            border: border,
                            accent: accent,
                          ),
                          style: GoogleFonts.notoSansEthiopic(
                            fontSize: 13,
                            color: textPrimary,
                          ),
                          dropdownColor: cardBg,
                          items: [
                            DropdownMenuItem<Session?>(
                              value: null,
                              child: Text(
                                'ሁሉም ክፍለ ጊዜያት',
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.notoSansEthiopic(
                                  fontSize: 13,
                                  color: textPrimary,
                                ),
                              ),
                            ),
                            ...Session.values.map(
                              (session) => DropdownMenuItem(
                                value: session,
                                child: Text(
                                  _sessionLabel(session),
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.notoSansEthiopic(
                                    fontSize: 13,
                                    color: textPrimary,
                                  ),
                                ),
                              ),
                            ),
                          ],
                          onChanged: (val) =>
                              setState(() => _selectedSession = val),
                        ),
                      ),
                    ],
                  ),
                  if (filterableFields.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<dynamic>(
                            initialValue: _dynamicFilterField,
                            isExpanded: true,
                            decoration: _dropdownDecoration(
                              label: 'በ... ማጣራት',
                              isDark: isDark,
                              textPrimary: textPrimary,
                              textSecondary: textSecondary,
                              border: border,
                              accent: accent,
                            ),
                            style: GoogleFonts.notoSansEthiopic(
                              fontSize: 13,
                              color: textPrimary,
                            ),
                            dropdownColor: cardBg,
                            items: [
                              DropdownMenuItem<dynamic>(
                                value: null,
                                child: Text(
                                  'ምንም',
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.notoSansEthiopic(
                                    fontSize: 13,
                                    color: textPrimary,
                                  ),
                                ),
                              ),
                              ...filterableFields.map(
                                (field) => DropdownMenuItem<dynamic>(
                                  value: field,
                                  child: Text(
                                    field['name']?.toString() ?? '',
                                    overflow: TextOverflow.ellipsis,
                                    style: GoogleFonts.notoSansEthiopic(
                                      fontSize: 13,
                                      color: textPrimary,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                            onChanged: (val) => setState(() {
                              _dynamicFilterField = val;
                              _selectedDynamicOptionId = null;
                            }),
                          ),
                        ),
                        if (_dynamicFilterField != null) ...[
                          const SizedBox(width: 12),
                          Expanded(
                            child: DropdownButtonFormField<int?>(
                              initialValue: _selectedDynamicOptionId,
                              isExpanded: true,
                              decoration: _dropdownDecoration(
                                label: _dynamicFilterField?['name'] ?? 'ምርጫ',
                                isDark: isDark,
                                textPrimary: textPrimary,
                                textSecondary: textSecondary,
                                border: border,
                                accent: accent,
                              ),
                              style: GoogleFonts.notoSansEthiopic(
                                fontSize: 13,
                                color: textPrimary,
                              ),
                              dropdownColor: cardBg,
                              items: [
                                DropdownMenuItem<int?>(
                                  value: null,
                                  child: Text(
                                    'ሁሉም ${_dynamicFilterField?['name'] ?? 'ምርጫዎች'}',
                                    overflow: TextOverflow.ellipsis,
                                    style: GoogleFonts.notoSansEthiopic(
                                      fontSize: 13,
                                      color: textPrimary,
                                    ),
                                  ),
                                ),
                                ...(_dynamicFilterField?['options']
                                            as List<dynamic>? ??
                                        [])
                                    .map(
                                  (opt) => DropdownMenuItem<int?>(
                                    value: opt['id'] as int,
                                    child: Text(
                                      opt['option_value']?.toString() ?? '',
                                      overflow: TextOverflow.ellipsis,
                                      style: GoogleFonts.notoSansEthiopic(
                                        fontSize: 13,
                                        color: textPrimary,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                              onChanged: (val) => setState(
                                () => _selectedDynamicOptionId = val,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: _fetchSummary,
                      icon: const Icon(Icons.search_rounded, size: 19),
                      label: Text(
                        'ማጣሪያዎችን ተግብር',
                        style: GoogleFonts.notoSansEthiopic(
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        backgroundColor: accent,
                        foregroundColor: onAccent,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDatePresetChips({
    required bool isDark,
    required Color border,
    required Color accent,
    required Color onAccent,
    required Color textPrimary,
    required Color textSecondary,
  }) {
    final presets = ['Today', 'This Week', 'This Month', 'This Year'];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          ...presets.map((preset) {
            final isSelected = _selectedPreset == preset;
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                label: Text(
                  _presetTranslations[preset]!,
                  style: GoogleFonts.notoSansEthiopic(
                    fontSize: 12.5,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                    color: isSelected ? onAccent : textPrimary,
                  ),
                ),
                selected: isSelected,
                showCheckmark: false,
                selectedColor: accent,
                backgroundColor:
                    isDark ? AppColors.darkSurface2 : AppColors.backgroundColor,
                side: BorderSide(color: isSelected ? accent : border),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(999),
                ),
                onSelected: (selected) {
                  if (selected) _setDateRangePreset(preset);
                },
              ),
            );
          }),
          InkWell(
            onTap: _selectCustomDateRange,
            borderRadius: BorderRadius.circular(999),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: _selectedPreset == 'Custom'
                    ? accent
                    : (isDark
                        ? AppColors.darkSurface2
                        : AppColors.backgroundColor),
                borderRadius: BorderRadius.circular(999),
                border: Border.all(
                  color: _selectedPreset == 'Custom' ? accent : border,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.calendar_today_rounded,
                    size: 14,
                    color: _selectedPreset == 'Custom'
                        ? onAccent
                        : textSecondary,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    _selectedPreset == 'Custom'
                        ? '${_selectedDateRange.start} - ${_selectedDateRange.end}'
                        : _presetTranslations['Custom']!,
                    style: GoogleFonts.notoSansEthiopic(
                      fontSize: 12.5,
                      fontWeight: _selectedPreset == 'Custom'
                          ? FontWeight.w600
                          : FontWeight.w500,
                      color: _selectedPreset == 'Custom'
                          ? onAccent
                          : textPrimary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOverallStatsGrid(
    Map<String, dynamic> stats, {
    required bool isDark,
    required Color cardBg,
    required Color border,
  }) {
    final double overallPercentage =
        double.tryParse(stats['overall_percentage']?.toString() ?? '0.0') ??
            0.0;
    final int uniqueDays = stats['unique_days_count'] ?? 0;

    final info = isDark ? AppColors.infoDark : AppColors.infoLight;
    final success = isDark ? AppColors.successDark : AppColors.successLight;
    final warning = isDark ? AppColors.warningDark : AppColors.warningLight;
    final danger = isDark ? AppColors.dangerDark : AppColors.dangerLight;
    final neutral =
        isDark ? AppColors.textDarkSecondary : AppColors.textSecondary;
    final gold = isDark ? AppColors.accentDark : AppColors.accentColor;

    final items = [
      (
        title: 'መዝገብ ያለባቸው ቀናት',
        value: uniqueDays.toString(),
        icon: Icons.event_available_rounded,
        color: neutral,
      ),
      (
        title: 'የመገኘት መጠን',
        value: '${overallPercentage.toStringAsFixed(1)}%',
        icon: Icons.analytics_rounded,
        color: info,
      ),
      (
        title: 'ጠቅላላ የተገኙ',
        value: (stats['total_present'] ?? 0).toString(),
        icon: Icons.check_circle_outline_rounded,
        color: success,
      ),
      (
        title: 'ጠቅላላ የቀሩ',
        value: (stats['total_absent'] ?? 0).toString(),
        icon: Icons.cancel_outlined,
        color: danger,
      ),
      (
        title: 'ጠቅላላ ያረፈዱ',
        value: (stats['total_late'] ?? 0).toString(),
        icon: Icons.schedule_rounded,
        color: warning,
      ),
      (
        title: 'በፈቃድ የቀሩ',
        value: (stats['total_permission'] ?? 0).toString(),
        icon: Icons.assignment_turned_in_outlined,
        color: gold,
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final crossAxisCount = constraints.maxWidth >= 520 ? 3 : 2;
        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: items.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            mainAxisExtent: 88,
          ),
          itemBuilder: (context, index) {
            final item = items[index];
            return _buildStatCard(
              item.title,
              item.value,
              item.icon,
              item.color,
              isDark: isDark,
              cardBg: cardBg,
              border: border,
            );
          },
        );
      },
    );
  }

  Widget _buildStatCard(
    String title,
    String value,
    IconData icon,
    Color color, {
    required bool isDark,
    required Color cardBg,
    required Color border,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: color.withValues(alpha: isDark ? 0.28 : 0.22),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.notoSansEthiopic(
                    fontSize: 11.5,
                    color: color,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Icon(icon, size: 17, color: color),
            ],
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: GoogleFonts.notoSerifEthiopic(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: color,
                height: 1.15,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStudentDataTable(
    List<Map<String, dynamic>> students, {
    required bool isDark,
    required Color cardBg,
    required Color border,
    required Color accent,
    required Color textPrimary,
    required Color textSecondary,
  }) {
    final success = isDark ? AppColors.successDark : AppColors.successLight;
    final warning = isDark ? AppColors.warningDark : AppColors.warningLight;
    final danger = isDark ? AppColors.dangerDark : AppColors.dangerLight;
    final headerStyle = GoogleFonts.notoSansEthiopic(
      fontSize: 12.5,
      fontWeight: FontWeight.w700,
      color: textPrimary,
    );
    final cellStyle = GoogleFonts.notoSansEthiopic(
      fontSize: 13,
      color: textPrimary,
    );

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: border),
      ),
      clipBehavior: Clip.antiAlias,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          headingRowColor: WidgetStateProperty.all(
            accent.withValues(alpha: isDark ? 0.14 : 0.08),
          ),
          dividerThickness: 0.7,
          horizontalMargin: 16,
          columnSpacing: 22,
          showCheckboxColumn: false,
          columns: [
            DataColumn(
              label: Text(
                AppLocalizations.of(context)?.attendanceColumnIndex ?? '#',
                style: headerStyle,
              ),
            ),
            DataColumn(
              label: Text(
                AppLocalizations.of(context)?.attendanceColumnName ?? 'ስም',
                style: headerStyle,
              ),
            ),
            DataColumn(
              label: Text(
                AppLocalizations.of(context)?.attendanceColumnPresent ??
                    'የተገኘ',
                style: headerStyle,
              ),
              numeric: true,
            ),
            DataColumn(
              label: Text(
                AppLocalizations.of(context)?.attendanceColumnAbsent ?? 'የቀረ',
                style: headerStyle,
              ),
              numeric: true,
            ),
            DataColumn(
              label: Text(
                AppLocalizations.of(context)?.attendanceColumnLate ?? 'ያረፈደ',
                style: headerStyle,
              ),
              numeric: true,
            ),
            DataColumn(
              label: Text(
                AppLocalizations.of(context)?.attendanceColumnPercent ??
                    'መቶኛ %',
                style: headerStyle,
              ),
              numeric: true,
            ),
          ],
          rows: students.asMap().entries.map((entry) {
            final index = entry.key;
            final student = entry.value;
            final double percentage =
                double.tryParse(student['percentage']?.toString() ?? '0.0') ??
                    0.0;

            final uniqueHeroTag = 'student-name-${student['user_id']}';
            final pctColor = percentage >= 80
                ? success
                : (percentage >= 50 ? warning : danger);

            return DataRow(
              onSelectChanged: (selected) {
                if (selected != null && selected) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => UserAttendanceDetailScreen(
                        userId: student['user_id'],
                        userName: student['full_name'],
                        heroTag: uniqueHeroTag,
                      ),
                    ),
                  );
                }
              },
              cells: [
                DataCell(
                  Text(
                    (index + 1).toString(),
                    style: GoogleFonts.notoSansEthiopic(
                      fontSize: 12.5,
                      color: textSecondary,
                    ),
                  ),
                ),
                DataCell(
                  Hero(
                    tag: uniqueHeroTag,
                    child: Material(
                      color: Colors.transparent,
                      child: Text(
                        student['full_name'] ?? 'ያልታወቀ',
                        style: cellStyle.copyWith(fontWeight: FontWeight.w500),
                      ),
                    ),
                  ),
                ),
                DataCell(
                  Text(
                    (student['present_count'] ?? 0).toString(),
                    style: cellStyle,
                  ),
                ),
                DataCell(
                  Text(
                    (student['absent_count'] ?? 0).toString(),
                    style: cellStyle,
                  ),
                ),
                DataCell(
                  Text(
                    (student['late_count'] ?? 0).toString(),
                    style: cellStyle,
                  ),
                ),
                DataCell(
                  Text(
                    '${percentage.toStringAsFixed(1)}%',
                    style: GoogleFonts.notoSansEthiopic(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: pctColor,
                    ),
                  ),
                ),
              ],
            );
          }).toList(),
        ),
      ),
    );
  }
}
