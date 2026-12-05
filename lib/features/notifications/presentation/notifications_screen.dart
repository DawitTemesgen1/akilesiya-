import 'package:amde_haymanot_abalat_guday/core/constants/app_colors.dart';
import 'package:amde_haymanot_abalat_guday/core/providers/theme_provider.dart';
import 'package:amde_haymanot_abalat_guday/features/admin/data/governance_service.dart';
import 'package:amde_haymanot_abalat_guday/features/admin/presentation/approval_inbox_screen.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  bool _isLoading = true;
  List<Map<String, dynamic>> _items = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _isLoading = true);
    final res = await GovernanceService.getNotifications();
    if (!mounted) return;
    setState(() {
      _items = res['success'] == true
          ? List<Map<String, dynamic>>.from(
              (res['data'] as List? ?? [])
                  .map((e) => Map<String, dynamic>.from(e)),
            )
          : [];
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.watch<ThemeProvider>().isDarkMode(context);
    final bg = isDark ? AppColors.darkBackground : AppColors.backgroundColor;
    final cardBg = isDark ? AppColors.darkSurface : AppColors.surfaceColor;
    final border = isDark ? AppColors.darkBorder : AppColors.borderColor;
    final accent = isDark ? AppColors.darkPrimary : AppColors.primaryColor;
    final textPrimary =
        isDark ? AppColors.textDarkPrimary : AppColors.textPrimary;
    final textSecondary =
        isDark ? AppColors.textDarkSecondary : AppColors.textSecondary;

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: bg,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: textPrimary),
        title: Text(
          'ማሳወቂያዎች',
          style: GoogleFonts.notoSerifEthiopic(
            fontWeight: FontWeight.w700,
            fontSize: 18,
            color: textPrimary,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () async {
              await GovernanceService.markAllNotificationsRead();
              _load();
            },
            child: Text(
              'ሁሉንም አንብብ',
              style: GoogleFonts.notoSansEthiopic(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: accent,
              ),
            ),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Divider(height: 1, thickness: 1, color: border),
        ),
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator(color: accent))
          : _items.isEmpty
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.notifications_none_rounded,
                          size: 48, color: textSecondary),
                      const SizedBox(height: 12),
                      Text(
                        'ምንም ማሳወቂያ የለም።',
                        style: GoogleFonts.notoSansEthiopic(
                          fontSize: 14,
                          color: textSecondary,
                        ),
                      ),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _load,
                  color: accent,
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 680),
                      child: ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 14, 16, 32),
                        itemCount: _items.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final item = _items[index];
                          final isRead = item['is_read'] == 1;
                          return Container(
                            decoration: BoxDecoration(
                              color: isRead
                                  ? cardBg
                                  : accent.withValues(
                                      alpha: isDark ? 0.14 : 0.07),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: isRead
                                    ? border
                                    : accent.withValues(alpha: 0.35),
                              ),
                            ),
                            child: ListTile(
                              leading: Icon(
                                isRead
                                    ? Icons.notifications_none_rounded
                                    : Icons.notifications_active_rounded,
                                color: isRead ? textSecondary : accent,
                              ),
                              title: Text(
                                item['title']?.toString() ?? '',
                                style: GoogleFonts.notoSansEthiopic(
                                  fontWeight:
                                      isRead ? FontWeight.w500 : FontWeight.w700,
                                  fontSize: 14,
                                  color: textPrimary,
                                ),
                              ),
                              subtitle: (item['body']?.toString() ?? '')
                                      .isNotEmpty
                                  ? Text(
                                      item['body'].toString(),
                                      style: GoogleFonts.notoSansEthiopic(
                                        fontSize: 12.5,
                                        color: textSecondary,
                                      ),
                                    )
                                  : null,
                              onTap: () async {
                                if (!isRead && item['id'] is int) {
                                  await GovernanceService.markNotificationRead(
                                      item['id'] as int);
                                }
                                if (!context.mounted) return;
                                final type = item['type']?.toString() ?? '';
                                if (type.contains('APPROVAL') ||
                                    type.contains('ACTING_CHAIR') ||
                                    type.contains('SEBSABI')) {
                                  await Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          const ApprovalInboxScreen(),
                                    ),
                                  );
                                }
                                _load();
                              },
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ),
    );
  }
}
