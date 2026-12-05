import 'package:amde_haymanot_abalat_guday/core/constants/app_colors.dart';
import 'package:amde_haymanot_abalat_guday/core/providers/theme_provider.dart';
import 'package:amde_haymanot_abalat_guday/features/admin/data/governance_service.dart';
import 'package:amde_haymanot_abalat_guday/shared/widgets/admin_ux_helpers.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

/// Soft-Delete Trash & Restore Screen (መጣያ):
/// Deleted items are never permanently erased; kept forever and restorable
/// by ቁጥጥር ክፍል, ሰብሳቢ, and ዋና ጸሐፊ.
class TrashScreen extends StatefulWidget {
  const TrashScreen({super.key});

  @override
  State<TrashScreen> createState() => _TrashScreenState();
}

class _TrashScreenState extends State<TrashScreen> {
  bool _isLoading = true;
  List<Map<String, dynamic>> _items = [];

  @override
  void initState() {
    super.initState();
    _loadTrash();
  }

  Future<void> _loadTrash() async {
    setState(() => _isLoading = true);
    final res = await GovernanceService.listTrash();
    if (!mounted) return;
    if (res['success'] == true) {
      setState(() {
        _items = List<Map<String, dynamic>>.from(
          (res['data'] as List? ?? []).map((e) => Map<String, dynamic>.from(e)),
        );
        _isLoading = false;
      });
    } else {
      setState(() => _isLoading = false);
      AdminUxHelpers.showFeedback(
        context,
        message: res['message']?.toString() ?? 'መጣያን መጫን አልተሳካም።',
        isError: true,
      );
    }
  }

  Future<void> _restore(Map<String, dynamic> item) async {
    final res = await GovernanceService.restoreTrashItem(
      entityType: item['entity_type'].toString(),
      id: item['id'].toString(),
    );
    if (!mounted) return;
    final ok = res['success'] == true;
    AdminUxHelpers.showFeedback(
      context,
      message: res['message']?.toString() ?? (ok ? 'ተመልሷል።' : 'ስህተት ተከስቷል።'),
      isError: !ok,
    );
    if (ok) _loadTrash();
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
          'መጣያ (የተሰረዙ መረጃዎች)',
          style: GoogleFonts.notoSerifEthiopic(
            fontWeight: FontWeight.w700,
            fontSize: 18,
            color: textPrimary,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'አድስ',
            onPressed: _loadTrash,
            icon: Icon(Icons.refresh_rounded, color: textPrimary),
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
                      Icon(Icons.delete_sweep_outlined,
                          size: 48, color: textSecondary),
                      const SizedBox(height: 12),
                      Text(
                        'መጣያው ባዶ ነው።',
                        style: GoogleFonts.notoSansEthiopic(
                          fontSize: 14,
                          color: textSecondary,
                        ),
                      ),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _loadTrash,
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
                          return Container(
                            decoration: BoxDecoration(
                              color: cardBg,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: border),
                            ),
                            child: ListTile(
                              contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 6),
                              leading: Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: accent.withValues(
                                      alpha: isDark ? 0.16 : 0.10),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Icon(Icons.restore_from_trash_rounded,
                                    color: accent, size: 21),
                              ),
                              title: Text(
                                item['title']?.toString() ?? 'ያልታወቀ',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.notoSansEthiopic(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 14,
                                  color: textPrimary,
                                ),
                              ),
                              subtitle: Text(
                                '${item['entity_label']} • የሰረዘው፦ ${item['deleted_by_name'] ?? 'አስተዳዳሪ'}',
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.notoSansEthiopic(
                                  fontSize: 12,
                                  color: textSecondary,
                                ),
                              ),
                              trailing: FilledButton.tonalIcon(
                                onPressed: () => _restore(item),
                                icon: const Icon(Icons.restore_rounded, size: 17),
                                label: Text(
                                  'መልስ',
                                  style: GoogleFonts.notoSansEthiopic(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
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
