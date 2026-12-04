// lib/screens/attendance_summary_screen.dart

import 'package:amde_haymanot_abalat_guday/l10n/app_localizations.dart';
import 'package:amde_haymanot_abalat_guday/shared/models/etcalendar.dart';
import 'package:amde_haymanot_abalat_guday/core/providers/profile_config_provider.dart';
import 'package:amde_haymanot_abalat_guday/features/attendance/presentation/attendance_detail.dart';
import 'package:amde_haymanot_abalat_guday/features/attendance/data/attendance_service.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax/iconsax.dart';
import 'package:provider/provider.dart';
import 'package:amde_haymanot_abalat_guday/core/providers/theme_provider.dart';

// --- UI Theme Constants ---
// --- UI Theme Constants (Moved to State) ---
// const Color primaryColor = Color.fromARGB(255, 1, 37, 100);
// const Color surfaceColor = Color(0xFFF4F7FC);
// const Color onSurfaceColor = Color(0xFF212529);
// const Color subtleTextColor = Color(0xFF6C757D);
const Color successColor = Color(0xFF198754);
const Color warningColor = Color(0xFFFD7E14);
const Color dangerColor = Color(0xFFDC3545);
const Color permissionColor = Color(0xFF0D6EFD);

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
  String _selectedPreset = 'This Week'; // This key remains in English for logic
  AttendanceType? _selectedAttendanceType;
  Session? _selectedSession;
  dynamic _dynamicFilterField;
  int? _selectedDynamicOptionId;

  Future<Map<String, dynamic>>? _summaryFuture;

  // Theme Getters
  Color get primaryColor =>
      Provider.of<ThemeProvider>(context).getPrimaryColor(context);
  Color get surfaceColor =>
      Provider.of<ThemeProvider>(context).getSurfaceColor(context);
  Color get onSurfaceColor =>
      Provider.of<ThemeProvider>(context).getOnSurfaceColor(context);
  Color get subtleTextColor =>
      Provider.of<ThemeProvider>(context).getSubtleTextColor(context);

  // Translation map for presets
  final Map<String, String> _presetTranslations = {
    'Today': 'ዛሬ',
    'This Week': 'በዚህ ሳምንት',
    'This Month': 'በዚህ ወር',
    'This Year': 'በዚህ ዓመት',
    'Custom': 'ብጁ',
  };

  @override
  void initState() {
    super.initState();
    // Initialize with "This Week" in E.C. and then fetch data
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
        int gregorianWeekday =
            etNow.toGregorian().weekday; // Sunday=7, Monday=1
        int daysToSubtract = gregorianWeekday == 7
            ? 0
            : gregorianWeekday; // Sunday is start of week
        etStart = EthiopianDate.fromGregorian(
            etNow.toGregorian().subtract(Duration(days: daysToSubtract)));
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
    if (startDate == null) return;

    final endDate = await showDialog<EthiopianDate>(
      context: context,
      builder: (context) =>
          EthiopianDatePickerDialog(initialDate: _selectedDateRange.end),
    );
    if (endDate == null) return;

    setState(() {
      _selectedDateRange = EthiopianDateRange(start: startDate, end: endDate);
      _selectedPreset = 'Custom';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: surfaceColor,
      appBar: AppBar(
        title: Text('የመገኘት ሪፖርት',
            style: GoogleFonts.poppins(
                fontWeight: FontWeight.bold, color: onSurfaceColor)),
        backgroundColor: surfaceColor,
        surfaceTintColor: surfaceColor,
        elevation: 1,
        iconTheme: IconThemeData(color: primaryColor),
      ),
      body: Column(
        children: [
          _buildFilterCard(),
          Expanded(
            child: FutureBuilder<Map<String, dynamic>>(
              future: _summaryFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(
                      child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Text('ስህተት: ${snapshot.error}',
                              textAlign: TextAlign.center,
                              style: GoogleFonts.poppins(
                                  color: Colors.red.shade700))));
                }
                final summaryData = snapshot.data ?? {};
                final overallStats =
                    summaryData['overall_stats'] as Map<String, dynamic>? ?? {};
                final studentStats = List<Map<String, dynamic>>.from(
                    summaryData['student_stats'] ?? []);

                if (studentStats.isEmpty) {
                  return Center(
                      child: Text('ለተመረጡት ማጣሪያዎች ምንም መዝገብ አልተገኘም።',
                          style: GoogleFonts.poppins(color: subtleTextColor)));
                }

                return SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildOverallStatsGrid(overallStats),
                      const SizedBox(height: 24),
                      Text('የተማሪዎች ዝርዝር (${studentStats.length})',
                          style: GoogleFonts.poppins(
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                              color: onSurfaceColor)),
                      const SizedBox(height: 8),
                      _buildStudentDataTable(studentStats),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterCard() {
    final profileConfig = context.watch<ProfileConfigProvider>();
    final filterableFields = profileConfig.customFields
        .where((f) => f['type'] == 'DROPDOWN')
        .toList();

    return ExpansionTile(
      title: Text('ማጣሪያዎች', style: TextStyle(color: onSurfaceColor)),
      leading: Icon(Iconsax.filter, color: primaryColor),
      initiallyExpanded: false,
      backgroundColor: surfaceColor,
      collapsedBackgroundColor: surfaceColor,
      collapsedIconColor: onSurfaceColor,
      iconColor: primaryColor,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Column(
            children: [
              _buildDatePresetChips(),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                      child: DropdownButtonFormField<AttendanceType?>(
                          initialValue: _selectedAttendanceType,
                          decoration: InputDecoration(
                              labelText: 'ዓይነት',
                              labelStyle: TextStyle(color: onSurfaceColor)),
                          style: TextStyle(color: onSurfaceColor),
                          dropdownColor: surfaceColor,
                          items: [
                            DropdownMenuItem<AttendanceType?>(
                                value: null,
                                child: Text('ሁሉም ዓይነቶች',
                                    style: TextStyle(color: onSurfaceColor))),
                            ...AttendanceType.values.map((type) =>
                                DropdownMenuItem(
                                    value: type,
                                    child: Text(type.name,
                                        style:
                                            TextStyle(color: onSurfaceColor))))
                          ],
                          onChanged: (val) =>
                              setState(() => _selectedAttendanceType = val))),
                  const SizedBox(width: 16),
                  Expanded(
                      child: DropdownButtonFormField<Session?>(
                          initialValue: _selectedSession,
                          decoration: InputDecoration(
                              labelText: 'ክፍለ ጊዜ',
                              labelStyle: TextStyle(color: onSurfaceColor)),
                          style: TextStyle(color: onSurfaceColor),
                          dropdownColor: surfaceColor,
                          items: [
                            DropdownMenuItem<Session?>(
                                value: null,
                                child: Text('ሁሉም ክፍለ ጊዜያት',
                                    style: TextStyle(color: onSurfaceColor))),
                            ...Session.values.map((session) => DropdownMenuItem(
                                value: session,
                                child: Text(session.name,
                                    style: TextStyle(color: onSurfaceColor))))
                          ],
                          onChanged: (val) =>
                              setState(() => _selectedSession = val))),
                ],
              ),
              if (filterableFields.isNotEmpty) ...[
                const SizedBox(height: 16),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                        child: DropdownButtonFormField<dynamic>(
                            initialValue: _dynamicFilterField,
                            hint: Text("በ... ማጣራት",
                                style: TextStyle(color: subtleTextColor)),
                            decoration: InputDecoration(
                                labelText: 'በ... ማጣራት',
                                labelStyle: TextStyle(color: onSurfaceColor)),
                            style: TextStyle(color: onSurfaceColor),
                            dropdownColor: surfaceColor,
                            items: [
                              DropdownMenuItem<dynamic>(
                                  value: null,
                                  child: Text("ምንም",
                                      style: TextStyle(color: onSurfaceColor))),
                              ...filterableFields.map((field) =>
                                  DropdownMenuItem<dynamic>(
                                      value: field,
                                      child: Text(field['name'],
                                          style: TextStyle(
                                              color: onSurfaceColor))))
                            ],
                            onChanged: (val) => setState(() {
                                  _dynamicFilterField = val;
                                  _selectedDynamicOptionId = null;
                                }))),
                    if (_dynamicFilterField != null) ...[
                      const SizedBox(width: 16),
                      Expanded(
                          child: DropdownButtonFormField<int?>(
                              initialValue: _selectedDynamicOptionId,
                              hint: Text(
                                  'ሁሉም ${_dynamicFilterField?['name'] ?? 'ምርጫዎች'}',
                                  style: TextStyle(color: subtleTextColor)),
                              decoration: InputDecoration(
                                  labelText:
                                      _dynamicFilterField?['name'] ?? 'ምርጫ',
                                  labelStyle: TextStyle(color: onSurfaceColor)),
                              style: TextStyle(color: onSurfaceColor),
                              dropdownColor: surfaceColor,
                              items: [
                                DropdownMenuItem<int?>(
                                    value: null,
                                    child: Text(
                                        'ሁሉም ${_dynamicFilterField?['name'] ?? 'ምርጫዎች'}',
                                        style:
                                            TextStyle(color: onSurfaceColor))),
                                ...(_dynamicFilterField?['options']
                                            as List<dynamic>? ??
                                        [])
                                    .map((opt) => DropdownMenuItem(
                                        value: opt['id'] as int,
                                        child: Text(opt['option_value'],
                                            style: TextStyle(
                                                color: onSurfaceColor))))
                              ],
                              onChanged: (val) => setState(
                                  () => _selectedDynamicOptionId = val)))
                    ],
                  ],
                ),
              ],
              const SizedBox(height: 20),
              SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                      onPressed: _fetchSummary,
                      icon: const Icon(Iconsax.search_normal),
                      label: const Text("ማጣሪያዎችን ተግብር"),
                      style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          backgroundColor: primaryColor,
                          foregroundColor: Colors.white))),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDatePresetChips() {
    final presets = ['Today', 'This Week', 'This Month', 'This Year'];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          ...presets
              .map((preset) => Padding(
                    padding: const EdgeInsets.only(right: 8.0),
                    child: ChoiceChip(
                      label: Text(_presetTranslations[preset]!),
                      selected: _selectedPreset == preset,
                      onSelected: (selected) {
                        if (selected) _setDateRangePreset(preset);
                      },
                    ),
                  ))
              ,
          const SizedBox(width: 8),
          InkWell(
            onTap: _selectCustomDateRange,
            borderRadius: BorderRadius.circular(20),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: _selectedPreset == 'Custom'
                    ? primaryColor.withValues(alpha: 0.1)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: _selectedPreset == 'Custom'
                      ? primaryColor
                      : onSurfaceColor.withValues(alpha: 0.12),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Iconsax.calendar_1,
                    size: 16,
                    color: _selectedPreset == 'Custom'
                        ? primaryColor
                        : onSurfaceColor.withValues(alpha: 0.6),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    _selectedPreset == 'Custom'
                        ? '${_selectedDateRange.start.toString()} - ${_selectedDateRange.end.toString()}'
                        : _presetTranslations['Custom']!,
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: _selectedPreset == 'Custom'
                          ? FontWeight.w600
                          : FontWeight.w400,
                      color: _selectedPreset == 'Custom'
                          ? primaryColor
                          : onSurfaceColor.withValues(alpha: 0.6),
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

  Widget _buildOverallStatsGrid(Map<String, dynamic> stats) {
    final double overallPercentage =
        double.tryParse(stats['overall_percentage']?.toString() ?? '0.0') ??
            0.0;
    final int uniqueDays = stats['unique_days_count'] ?? 0;

    return Column(
      children: [
        GridView.count(
          crossAxisCount: 3,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 1.8,
          children: [
            _buildStatCard('መዝገብ ያለባቸው ቀናት', uniqueDays.toString(),
                Iconsax.calendar_tick, Colors.blueGrey),
            _buildStatCard(
                'የመገኘት መጠን',
                '${overallPercentage.toStringAsFixed(1)}%',
                Iconsax.chart_2,
                Colors.blue),
            _buildStatCard('ጠቅላላ የቀሩ', (stats['total_absent'] ?? 0).toString(),
                Iconsax.close_circle, dangerColor),
            _buildStatCard(
                'ጠቅላላ የተገኙ',
                (stats['total_present'] ?? 0).toString(),
                Iconsax.tick_circle,
                successColor),
            _buildStatCard('ጠቅላላ ያረፈዱ', (stats['total_late'] ?? 0).toString(),
                Iconsax.clock, warningColor),
            _buildStatCard(
                'ጠቅላላ በፈቃድ የቀሩ',
                (stats['total_permission'] ?? 0).toString(),
                Iconsax.document_text,
                permissionColor),
          ],
        ),
      ],
    );
  }

  Widget _buildStatCard(
      String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
          color: color.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withValues(alpha: 0.2))),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                  child: Text(title,
                      style: GoogleFonts.poppins(
                          fontSize: 11,
                          color: color,
                          fontWeight: FontWeight.w600),
                      overflow: TextOverflow.ellipsis)),
              Icon(icon, size: 16, color: color),
            ],
          ),
          Text(value,
              style: GoogleFonts.poppins(
                  fontSize: 22, fontWeight: FontWeight.bold, color: color)),
        ],
      ),
    );
  }
// lib/role_based/attendance_summary_screen.dart

// ... (keep the rest of the file the same)

  Widget _buildStudentDataTable(List<Map<String, dynamic>> students) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: BorderSide(color: Colors.grey.shade300)),
      clipBehavior: Clip.antiAlias,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          headingRowColor:
              WidgetStateProperty.all(primaryColor.withValues(alpha: 0.1)),
          showCheckboxColumn: false,
          // =========== THE FIX IS HERE ===========
          // The 'const' keyword has been removed from this list.
          columns: [
            DataColumn(
                label: Text(
                    AppLocalizations.of(context)?.attendanceColumnIndex ??
                        '#')),
            DataColumn(
                label: Text(
                    AppLocalizations.of(context)?.attendanceColumnName ??
                        'Name')),
            DataColumn(
                label: Text(
                    AppLocalizations.of(context)?.attendanceColumnPresent ??
                        'Present'),
                numeric: true),
            DataColumn(
                label: Text(
                    AppLocalizations.of(context)?.attendanceColumnAbsent ??
                        'Absent'),
                numeric: true),
            DataColumn(
                label: Text(
                    AppLocalizations.of(context)?.attendanceColumnLate ??
                        'Late'),
                numeric: true),
            DataColumn(
                label: Text(
                    AppLocalizations.of(context)?.attendanceColumnPercent ??
                        'Percent %'),
                numeric: true),
          ],
          // =======================================
          rows: students.asMap().entries.map((entry) {
            final index = entry.key;
            final student = entry.value;
            final double percentage =
                double.tryParse(student['percentage']?.toString() ?? '0.0') ??
                    0.0;

            final uniqueHeroTag = 'student-name-${student['user_id']}';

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
                      ));
                }
              },
              cells: [
                DataCell(Text((index + 1).toString(),
                    style: TextStyle(color: onSurfaceColor))),
                DataCell(
                  Hero(
                    tag: uniqueHeroTag,
                    child: Material(
                      color: Colors.transparent,
                      child: Text(student['full_name'] ?? 'N/A',
                          style: TextStyle(color: onSurfaceColor)),
                    ),
                  ),
                ),
                DataCell(Text((student['present_count'] ?? 0).toString(),
                    style: TextStyle(color: onSurfaceColor))),
                DataCell(Text((student['absent_count'] ?? 0).toString(),
                    style: TextStyle(color: onSurfaceColor))),
                DataCell(Text((student['late_count'] ?? 0).toString(),
                    style: TextStyle(color: onSurfaceColor))),
                DataCell(
                  Text(percentage.toStringAsFixed(1),
                      style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: percentage >= 80
                              ? successColor
                              : (percentage >= 50
                                  ? warningColor
                                  : dangerColor))),
                ),
              ],
            );
          }).toList(),
        ),
      ),
    );
  }
}

// ... (keep the rest of the file the same)}
