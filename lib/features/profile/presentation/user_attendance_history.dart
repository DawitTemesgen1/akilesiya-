import 'package:amde_haymanot_abalat_guday/core/constants/app_colors.dart';
import 'package:amde_haymanot_abalat_guday/core/providers/theme_provider.dart';
import 'package:amde_haymanot_abalat_guday/features/attendance/data/attendance_service.dart';
import 'package:amde_haymanot_abalat_guday/shared/models/etcalendar.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

class UserAttendanceHistoryScreen extends StatefulWidget {
  const UserAttendanceHistoryScreen({super.key});

  @override
  State<UserAttendanceHistoryScreen> createState() =>
      _UserAttendanceHistoryScreenState();
}

class _UserAttendanceHistoryScreenState
    extends State<UserAttendanceHistoryScreen> {
  late Future<List<dynamic>> _historyFuture;

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  void _loadHistory() {
    setState(() {
      _historyFuture = AttendanceService.getMyAttendanceHistory();
    });
  }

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

    final success = isDark ? AppColors.successDark : AppColors.successLight;
    final danger = isDark ? AppColors.dangerDark : AppColors.dangerLight;
    final info = isDark ? AppColors.infoDark : AppColors.infoLight;
    final warning = isDark ? AppColors.warningDark : AppColors.warningLight;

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
          'የመገኘት ታሪክ',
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
          child: RefreshIndicator(
            onRefresh: () async => _loadHistory(),
            color: primary,
            backgroundColor: surface,
            child: FutureBuilder<List<dynamic>>(
              future: _historyFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(
                    child: CircularProgressIndicator(color: primary),
                  );
                }
                if (snapshot.hasError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Container(
                        padding: const EdgeInsets.all(22),
                        decoration: BoxDecoration(
                          color: surface,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: border),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.cloud_off_rounded,
                              size: 34,
                              color: danger,
                            ),
                            const SizedBox(height: 10),
                            Text(
                              'የመገኘት ታሪክን መጫን አልተቻለም።',
                              textAlign: TextAlign.center,
                              style: GoogleFonts.notoSansEthiopic(
                                color: textPrimary,
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                              ),
                            ),
                            const SizedBox(height: 10),
                            TextButton(
                              onPressed: _loadHistory,
                              child: Text(
                                'እንደገና ሞክር',
                                style: GoogleFonts.notoSansEthiopic(
                                  color: primary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }

                final history = snapshot.data ?? [];
                if (history.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 32,
                        ),
                        decoration: BoxDecoration(
                          color: surface,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: border),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                color: primarySoft,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(
                                Icons.event_available_rounded,
                                size: 24,
                                color: primary,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'ምንም የመገኘት መዝገብ አልተገኘም',
                              textAlign: TextAlign.center,
                              style: GoogleFonts.notoSansEthiopic(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w700,
                                color: textPrimary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'መገኘትዎ ሲመዘገብ ዝርዝሩ እዚህ ይታያል።',
                              textAlign: TextAlign.center,
                              style: GoogleFonts.notoSansEthiopic(
                                fontSize: 12,
                                color: textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }

                final present =
                    history.where((r) => r['status'] == 'present').length;
                final absent =
                    history.where((r) => r['status'] == 'absent').length;
                final permission =
                    history.where((r) => r['status'] == 'permission').length;
                final lateCount =
                    history.where((r) => r['status'] == 'late').length;

                return CustomScrollView(
                  physics: const AlwaysScrollableScrollPhysics(
                    parent: BouncingScrollPhysics(),
                  ),
                  slivers: [
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 18),
                        child: Row(
                          children: [
                            Expanded(
                              child: _SummaryStatCard(
                                label: 'ተገኝቷል',
                                count: present,
                                color: success,
                                icon: Icons.check_circle_outline_rounded,
                                surface: surface,
                                border: border,
                                textPrimary: textPrimary,
                                textSecondary: textSecondary,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _SummaryStatCard(
                                label: 'ቀርቷል',
                                count: absent,
                                color: danger,
                                icon: Icons.cancel_outlined,
                                surface: surface,
                                border: border,
                                textPrimary: textPrimary,
                                textSecondary: textSecondary,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _SummaryStatCard(
                                label: 'ፈቃድ',
                                count: permission,
                                color: info,
                                icon: Icons.description_outlined,
                                surface: surface,
                                border: border,
                                textPrimary: textPrimary,
                                textSecondary: textSecondary,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _SummaryStatCard(
                                label: 'አርፍዷል',
                                count: lateCount,
                                color: warning,
                                icon: Icons.schedule_rounded,
                                surface: surface,
                                border: border,
                                textPrimary: textPrimary,
                                textSecondary: textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 40),
                      sliver: SliverList.builder(
                        itemCount: history.length,
                        itemBuilder: (context, index) => _AttendanceTimelineItem(
                          record: history[index],
                          isFirst: index == 0,
                          isLast: index == history.length - 1,
                          isDark: isDark,
                          bgColor: bgColor,
                          surface: surface,
                          border: border,
                          textPrimary: textPrimary,
                          textSecondary: textSecondary,
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _SummaryStatCard extends StatelessWidget {
  final String label;
  final int count;
  final Color color;
  final IconData icon;
  final Color surface;
  final Color border;
  final Color textPrimary;
  final Color textSecondary;

  const _SummaryStatCard({
    required this.label,
    required this.count,
    required this.color,
    required this.icon,
    required this.surface,
    required this.border,
    required this.textPrimary,
    required this.textSecondary,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 6),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: border),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 21),
          const SizedBox(height: 6),
          Text(
            '$count',
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w700,
              color: textPrimary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: GoogleFonts.notoSansEthiopic(
              fontSize: 10.5,
              color: textSecondary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _AttendanceTimelineItem extends StatelessWidget {
  final dynamic record;
  final bool isFirst;
  final bool isLast;
  final bool isDark;
  final Color bgColor;
  final Color surface;
  final Color border;
  final Color textPrimary;
  final Color textSecondary;

  const _AttendanceTimelineItem({
    required this.record,
    required this.isFirst,
    required this.isLast,
    required this.isDark,
    required this.bgColor,
    required this.surface,
    required this.border,
    required this.textPrimary,
    required this.textSecondary,
  });

  ({Color color, IconData icon, String label}) _statusMeta(String status) {
    switch (status) {
      case 'present':
        return (
          color: isDark ? AppColors.successDark : AppColors.successLight,
          icon: Icons.check_rounded,
          label: 'ተገኝቷል',
        );
      case 'absent':
        return (
          color: isDark ? AppColors.dangerDark : AppColors.dangerLight,
          icon: Icons.close_rounded,
          label: 'ቀርቷል',
        );
      case 'late':
        return (
          color: isDark ? AppColors.warningDark : AppColors.warningLight,
          icon: Icons.schedule_rounded,
          label: 'አርፍዷል',
        );
      case 'permission':
        return (
          color: isDark ? AppColors.infoDark : AppColors.infoLight,
          icon: Icons.description_outlined,
          label: 'ፈቃድ',
        );
      default:
        return (
          color: textSecondary,
          icon: Icons.info_outline_rounded,
          label: '—',
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final status = (record['status']?.toString() ?? 'unknown').toLowerCase();
    final meta = _statusMeta(status);
    final warningColor =
        isDark ? AppColors.warningDark : AppColors.warningLight;

    String dateLabel;
    try {
      final dt = DateTime.parse(record['attendance_date'].toString());
      dateLabel = EthiopianDate.fromGregorian(dt).toString();
    } catch (_) {
      dateLabel = record['attendance_date']?.toString() ?? '—';
    }

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Timeline Rail
          SizedBox(
            width: 26,
            child: Column(
              children: [
                Container(
                  width: 2,
                  height: 18,
                  color: isFirst ? Colors.transparent : border,
                ),
                Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    color: bgColor,
                    shape: BoxShape.circle,
                    border: Border.all(color: meta.color, width: 2),
                  ),
                  child: Icon(meta.icon, size: 13, color: meta.color),
                ),
                Expanded(
                  child: Container(
                    width: 2,
                    color: isLast ? Colors.transparent : border,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),

          // Record Card
          Expanded(
            child: Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: surface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          dateLabel,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.notoSansEthiopic(
                            fontWeight: FontWeight.w700,
                            color: textPrimary,
                            fontSize: 13.5,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 3.5,
                        ),
                        decoration: BoxDecoration(
                          color: meta.color.withValues(
                            alpha: isDark ? 0.16 : 0.11,
                          ),
                          borderRadius: BorderRadius.circular(99),
                        ),
                        child: Text(
                          meta.label,
                          style: GoogleFonts.notoSansEthiopic(
                            color: meta.color,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 12,
                    runSpacing: 6,
                    children: [
                      _CompactMeta(
                        icon: Icons.category_outlined,
                        text: record['attendance_type']?.toString() ?? '—',
                        color: textSecondary,
                      ),
                      _CompactMeta(
                        icon: Icons.access_time_rounded,
                        text: record['session']?.toString() ?? '—',
                        color: textSecondary,
                      ),
                      if (status == 'late' && record['late_time'] != null)
                        _CompactMeta(
                          icon: Icons.timer_outlined,
                          text: '-${record['late_time']}',
                          color: warningColor,
                        ),
                    ],
                  ),
                  if (record['topic'] != null &&
                      record['topic'].toString().trim().isNotEmpty) ...[
                    Divider(height: 18, color: border),
                    Text(
                      record['topic'].toString(),
                      style: GoogleFonts.notoSansEthiopic(
                        color: textSecondary,
                        fontSize: 12.5,
                        height: 1.45,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CompactMeta extends StatelessWidget {
  final IconData icon;
  final String text;
  final Color color;

  const _CompactMeta({
    required this.icon,
    required this.text,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: color),
        const SizedBox(width: 4),
        Text(
          text,
          style: GoogleFonts.notoSansEthiopic(fontSize: 11.5, color: color),
        ),
      ],
    );
  }
}
