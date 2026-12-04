import 'package:amde_haymanot_abalat_guday/core/constants/app_colors.dart';
import 'package:amde_haymanot_abalat_guday/core/network/api_service.dart';
import 'package:amde_haymanot_abalat_guday/core/providers/theme_provider.dart';
import 'package:amde_haymanot_abalat_guday/features/family/data/family_service.dart';
import 'package:amde_haymanot_abalat_guday/features/family/presentation/family_detail.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:percent_indicator/percent_indicator.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';

class LinkedStudent {
  final String id;
  final String fullName;
  final String? profileImageUrl;
  final String? spiritualClass;
  final double overallGrade;
  final double attendancePercentage;
  final String? serviceStatus;
  final String? serviceSector;
  final String? lastTopic;

  LinkedStudent({
    required this.id,
    required this.fullName,
    this.profileImageUrl,
    this.spiritualClass,
    required this.overallGrade,
    required this.attendancePercentage,
    this.serviceStatus,
    this.serviceSector,
    this.lastTopic,
  });

  factory LinkedStudent.fromJson(Map<String, dynamic> json) {
    String? imageUrl = json['profile_image_url']?.toString();
    if (imageUrl != null &&
        imageUrl.trim().isNotEmpty &&
        !imageUrl.startsWith('http')) {
      final baseUrl = ApiService.baseUrl.replaceAll('/api', '');
      final cleanBase = baseUrl.endsWith('/')
          ? baseUrl.substring(0, baseUrl.length - 1)
          : baseUrl;
      final cleanPath =
          imageUrl.startsWith('/') ? imageUrl.substring(1) : imageUrl;
      imageUrl = '$cleanBase/$cleanPath';
    }

    return LinkedStudent(
      id: json['id'].toString(),
      fullName: json['full_name']?.toString() ?? 'ያልተገለጸ',
      profileImageUrl: imageUrl,
      spiritualClass: json['spiritual_class']?.toString() ?? '—',
      overallGrade: double.tryParse(json['overallGrade'].toString()) ?? 0.0,
      attendancePercentage:
          double.tryParse(json['attendancePercentage'].toString()) ?? 0.0,
      serviceStatus: (json['service_status'] ?? '').toString(),
      serviceSector: (json['service_sector'] ?? '').toString(),
      lastTopic: json['lastTopic']?.toString(),
    );
  }
}

class FamilyViewScreen extends StatefulWidget {
  const FamilyViewScreen({super.key});

  @override
  State<FamilyViewScreen> createState() => _FamilyViewScreenState();
}

class _FamilyViewScreenState extends State<FamilyViewScreen>
    with WidgetsBindingObserver {
  late Future<List<LinkedStudent>> _linkedStudentsFuture;

  Future<List<LinkedStudent>> _fetchLinkedStudents() async {
    final result = await FamilyService.getLinkedStudents();
    if (mounted && result['success'] == true) {
      final List<dynamic> data = result['data'] as List<dynamic>;
      return data
          .map((json) => LinkedStudent.fromJson(json as Map<String, dynamic>))
          .toList();
    } else {
      throw Exception(
        result['message'] ?? 'የተገናኙ ተማሪዎችን መጫን አልተቻለም።',
      );
    }
  }

  Future<void> _handleRefresh() async {
    try {
      setState(() {
        _linkedStudentsFuture = _fetchLinkedStudents();
      });
      await _linkedStudentsFuture;
    } catch (e) {
      debugPrint('Refresh Error: $e');
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _linkedStudentsFuture = _fetchLinkedStudents();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    if (state == AppLifecycleState.resumed) {
      setState(() {
        _linkedStudentsFuture = _fetchLinkedStudents();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.watch<ThemeProvider>().isDarkMode(context);
    final bgColor =
        isDark ? AppColors.darkBackground : AppColors.backgroundColor;
    final surface = isDark ? AppColors.darkSurface : AppColors.surfaceColor;
    final border = isDark ? AppColors.darkBorder : AppColors.borderColor;
    final primary = isDark ? AppColors.darkPrimary : AppColors.primaryColor;
    final textPrimary =
        isDark ? AppColors.textDarkPrimary : AppColors.textPrimary;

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
          'የቤተሰብ ክትትል',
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
            onRefresh: _handleRefresh,
            backgroundColor: surface,
            color: primary,
            child: FutureBuilder<List<LinkedStudent>>(
              future: _linkedStudentsFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return _LoadingShimmer(isDark: isDark);
                }
                if (snapshot.hasError) {
                  return _ErrorDisplay(
                    error: snapshot.error.toString(),
                    onRetry: _handleRefresh,
                  );
                }
                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return _EmptyState(onRefresh: _handleRefresh);
                }

                final students = snapshot.data!;
                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 36),
                  itemCount: students.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 14),
                  itemBuilder: (context, index) =>
                      _StudentDashboardCard(student: students[index]),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _StudentDashboardCard extends StatelessWidget {
  final LinkedStudent student;

  const _StudentDashboardCard({required this.student});

  Color _gradeColor(double grade, bool isDark) {
    if (grade >= 85) {
      return isDark ? AppColors.successDark : AppColors.successLight;
    }
    if (grade >= 50) {
      return isDark ? AppColors.warningDark : AppColors.warningLight;
    }
    return isDark ? AppColors.dangerDark : AppColors.dangerLight;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.watch<ThemeProvider>().isDarkMode(context);
    final surface = isDark ? AppColors.darkSurface : AppColors.surfaceColor;
    final border = isDark ? AppColors.darkBorder : AppColors.borderColor;
    final primary = isDark ? AppColors.darkPrimary : AppColors.primaryColor;
    final primarySoft =
        isDark ? AppColors.darkPrimarySoft : AppColors.primarySoft;
    final textPrimary =
        isDark ? AppColors.textDarkPrimary : AppColors.textPrimary;
    final textSecondary =
        isDark ? AppColors.textDarkSecondary : AppColors.textSecondary;
    final gold = isDark ? AppColors.accentDark : AppColors.accentColor;

    final hasImage = student.profileImageUrl != null &&
        student.profileImageUrl!.trim().isNotEmpty;
    final initial = student.fullName.trim().isNotEmpty
        ? student.fullName.trim().characters.first.toUpperCase()
        : 'አ';
    final gColor = _gradeColor(student.overallGrade, isDark);

    final statusLower = student.serviceStatus?.toLowerCase();
    final isActive = statusLower == 'active';
    final isOnBreak = statusLower == 'onbreak';
    final statusColor = isActive
        ? (isDark ? AppColors.successDark : AppColors.successLight)
        : (isOnBreak
            ? (isDark ? AppColors.warningDark : AppColors.warningLight)
            : (isDark ? AppColors.dangerDark : AppColors.dangerLight));
    final statusIcon = isActive
        ? Icons.check_circle_outline_rounded
        : (isOnBreak ? Icons.pause_circle_outline_rounded : Icons.cancel_outlined);
    final statusText = isActive
        ? ((student.serviceSector?.trim().isNotEmpty ?? false)
            ? student.serviceSector!
            : 'በአገልግሎት ላይ')
        : (isOnBreak ? 'በእረፍት ላይ' : 'አገልግሎት ላይ ያልሆነ');

    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => FamilyMemberDetailScreen(
              studentId: student.id,
              studentName: student.fullName,
            ),
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  padding: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: gold.withValues(alpha: 0.7),
                      width: 1.5,
                    ),
                  ),
                  child: CircleAvatar(
                    backgroundColor: primarySoft,
                    backgroundImage:
                        hasImage ? NetworkImage(student.profileImageUrl!) : null,
                    child: !hasImage
                        ? Text(
                            initial,
                            style: GoogleFonts.notoSerifEthiopic(
                              fontSize: 22,
                              color: primary,
                              fontWeight: FontWeight.w700,
                            ),
                          )
                        : null,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        student.fullName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.notoSerifEthiopic(
                          fontSize: 16.5,
                          fontWeight: FontWeight.w700,
                          color: textPrimary,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        'መንፈሳዊ ክፍል · ${student.spiritualClass ?? '—'}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.notoSansEthiopic(
                          color: textSecondary,
                          fontSize: 12.5,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right_rounded, color: textSecondary),
              ],
            ),
            Divider(height: 26, color: border),

            // Overall Grade Bar
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'አጠቃላይ ውጤት',
                  style: GoogleFonts.notoSansEthiopic(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: textSecondary,
                  ),
                ),
                Text(
                  '${student.overallGrade.toStringAsFixed(1)}%',
                  style: TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                    color: gColor,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            LinearPercentIndicator(
              padding: EdgeInsets.zero,
              percent: (student.overallGrade / 100).clamp(0.0, 1.0),
              lineHeight: 8,
              barRadius: const Radius.circular(6),
              progressColor: gColor,
              backgroundColor:
                  isDark ? AppColors.darkSurface2 : AppColors.surfaceMuted,
            ),

            if (student.lastTopic != null &&
                student.lastTopic!.trim().isNotEmpty) ...[
              const SizedBox(height: 14),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(11),
                decoration: BoxDecoration(
                  color: primarySoft,
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.menu_book_rounded, size: 17, color: primary),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        student.lastTopic!,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.notoSansEthiopic(
                          fontSize: 12,
                          color: textPrimary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 18),

            // Attendance & Service Status Row
            Row(
              children: [
                Expanded(
                  child: Column(
                    children: [
                      CircularPercentIndicator(
                        radius: 30,
                        lineWidth: 6.5,
                        percent:
                            (student.attendancePercentage / 100).clamp(0.0, 1.0),
                        center: Text(
                          '${student.attendancePercentage.toStringAsFixed(0)}%',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: textPrimary,
                          ),
                        ),
                        progressColor: primary,
                        backgroundColor: isDark
                            ? AppColors.darkSurface2
                            : AppColors.surfaceMuted,
                        circularStrokeCap: CircularStrokeCap.round,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'መገኘት',
                        style: GoogleFonts.notoSansEthiopic(
                          fontSize: 11.5,
                          color: textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    children: [
                      Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: statusColor.withValues(
                            alpha: isDark ? 0.16 : 0.1,
                          ),
                        ),
                        child: Icon(statusIcon, color: statusColor, size: 28),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        statusText,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: GoogleFonts.notoSansEthiopic(
                          color: textSecondary,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _LoadingShimmer extends StatelessWidget {
  final bool isDark;

  const _LoadingShimmer({required this.isDark});

  @override
  Widget build(BuildContext context) {
    final base = isDark ? AppColors.darkSurface : AppColors.surfaceMuted;
    final highlight = isDark ? AppColors.darkSurface2 : AppColors.surfaceColor;

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 36),
      itemCount: 3,
      separatorBuilder: (_, __) => const SizedBox(height: 14),
      itemBuilder: (_, __) => Shimmer.fromColors(
        baseColor: base,
        highlightColor: highlight,
        child: Container(
          height: 210,
          decoration: BoxDecoration(
            color: base,
            borderRadius: BorderRadius.circular(18),
          ),
        ),
      ),
    );
  }
}

class _ErrorDisplay extends StatelessWidget {
  final String error;
  final VoidCallback onRetry;

  const _ErrorDisplay({required this.error, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    final isDark = context.watch<ThemeProvider>().isDarkMode(context);
    final surface = isDark ? AppColors.darkSurface : AppColors.surfaceColor;
    final border = isDark ? AppColors.darkBorder : AppColors.borderColor;
    final primary = isDark ? AppColors.darkPrimary : AppColors.primaryColor;
    final onPrimary = isDark ? AppColors.darkOnPrimary : AppColors.onPrimary;
    final danger = isDark ? AppColors.dangerDark : AppColors.dangerLight;
    final textPrimary =
        isDark ? AppColors.textDarkPrimary : AppColors.textPrimary;
    final textSecondary =
        isDark ? AppColors.textDarkSecondary : AppColors.textSecondary;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: border),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.error_outline_rounded, color: danger, size: 42),
              const SizedBox(height: 12),
              Text(
                'መረጃውን መጫን አልተቻለም',
                style: GoogleFonts.notoSerifEthiopic(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                error.replaceAll('Exception: ', ''),
                textAlign: TextAlign.center,
                style: GoogleFonts.notoSansEthiopic(
                  color: textSecondary,
                  fontSize: 12.5,
                ),
              ),
              const SizedBox(height: 18),
              ElevatedButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh_rounded, size: 18),
                label: Text(
                  'እንደገና ሞክር',
                  style: GoogleFonts.notoSansEthiopic(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: primary,
                  foregroundColor: onPrimary,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(11),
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

class _EmptyState extends StatelessWidget {
  final VoidCallback onRefresh;

  const _EmptyState({required this.onRefresh});

  @override
  Widget build(BuildContext context) {
    final isDark = context.watch<ThemeProvider>().isDarkMode(context);
    final surface = isDark ? AppColors.darkSurface : AppColors.surfaceColor;
    final border = isDark ? AppColors.darkBorder : AppColors.borderColor;
    final primary = isDark ? AppColors.darkPrimary : AppColors.primaryColor;
    final primarySoft =
        isDark ? AppColors.darkPrimarySoft : AppColors.primarySoft;
    final textPrimary =
        isDark ? AppColors.textDarkPrimary : AppColors.textPrimary;
    final textSecondary =
        isDark ? AppColors.textDarkSecondary : AppColors.textSecondary;

    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 30,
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
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        color: primarySoft,
                        borderRadius: BorderRadius.circular(13),
                      ),
                      child: Icon(
                        Icons.family_restroom_rounded,
                        color: primary,
                        size: 26,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      'የተገናኘ ተማሪ የለም',
                      style: GoogleFonts.notoSerifEthiopic(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: textPrimary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'ከመለያዎ ጋር የተገናኘ የቤተሰብ አባል የለም። ለማገናኘት የሰንበት ት/ቤቱን አስተዳዳሪ ያነጋግሩ።',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.notoSansEthiopic(
                        color: textSecondary,
                        fontSize: 12.5,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextButton(
                      onPressed: onRefresh,
                      child: Text(
                        'አድስ',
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
          ),
        ),
      ),
    );
  }
}
