import 'package:amde_haymanot_abalat_guday/core/constants/app_colors.dart';
import 'package:amde_haymanot_abalat_guday/core/providers/theme_provider.dart';
import 'package:amde_haymanot_abalat_guday/features/admin/data/governance_service.dart';
import 'package:amde_haymanot_abalat_guday/features/admin/data/user_admin_service.dart';
import 'package:amde_haymanot_abalat_guday/shared/widgets/admin_ux_helpers.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

/// Unified Approval & Voting Inbox (የማጽደቂያ ጥያቄዎች):
/// Handles New Member (ዋና ጸሐፊ), 2-of-3 Acting Chair Delegation, >50% Majority Votes
/// (Promote/Revoke ሰብሳቢ & Revoke ቁጥጥር), 3-Step Batch Grade Publishing (Academic & Mezmur),
/// and አስጠኚ Service Status approvals.
class ApprovalInboxScreen extends StatefulWidget {
  const ApprovalInboxScreen({super.key});

  @override
  State<ApprovalInboxScreen> createState() => _ApprovalInboxScreenState();
}

class _ApprovalInboxScreenState extends State<ApprovalInboxScreen> {
  bool _isLoading = true;
  String _selectedFilter = 'ALL';
  List<Map<String, dynamic>> _requests = [];

  final _filters = const [
    (code: 'ALL', label: 'ሁሉም'),
    (code: 'GRADE_BATCH', label: 'ውጤት'),
    (code: 'NEW_MEMBER', label: 'አዲስ አባል'),
    (code: 'ACTING_CHAIR', label: 'ውክልና'),
    (code: 'PROMOTE_SEBSABI', label: 'ሹመት/ድምፅ'),
    (code: 'ASTEGNI_SERVICE_STATUS', label: 'አስጠኚ'),
  ];

  @override
  void initState() {
    super.initState();
    _loadApprovals();
  }

  Future<void> _loadApprovals() async {
    setState(() => _isLoading = true);
    final res = await GovernanceService.listApprovals();
    if (!mounted) return;
    if (res['success'] == true) {
      setState(() {
        _requests = List<Map<String, dynamic>>.from(
          (res['data'] as List? ?? []).map((e) => Map<String, dynamic>.from(e)),
        );
        _isLoading = false;
      });
    } else {
      setState(() => _isLoading = false);
      AdminUxHelpers.showFeedback(
        context,
        message: res['message']?.toString() ?? 'መረጃ መጫን አልተሳካም።',
        isError: true,
      );
    }
  }

  List<Map<String, dynamic>> get _filteredRequests {
    if (_selectedFilter == 'ALL') return _requests;
    if (_selectedFilter == 'PROMOTE_SEBSABI') {
      return _requests
          .where((r) => [
                'PROMOTE_SEBSABI',
                'REVOKE_SEBSABI',
                'REVOKE_KUTITIR',
                'RISKY_SEBSABI_ACTION',
              ].contains(r['request_type']))
          .toList();
    }
    return _requests
        .where((r) => r['request_type'] == _selectedFilter)
        .toList();
  }

  String _requestTypeLabel(String? type) {
    switch (type) {
      case 'NEW_MEMBER':
        return 'አዲስ አባል (ዋና ጸሐፊ)';
      case 'ACTING_CHAIR':
        return 'ጊዜያዊ የሰብሳቢ ውክልና (2/3)';
      case 'PROMOTE_SEBSABI':
        return 'የሰብሳቢ ሹመት (>50% ድምፅ)';
      case 'REVOKE_SEBSABI':
        return 'ሰብሳቢ ማንሳት (>50% ድምፅ)';
      case 'REVOKE_KUTITIR':
        return 'ቁጥጥር ክፍል ማንሳት (>50% ድምፅ)';
      case 'RISKY_SEBSABI_ACTION':
        return 'ጥንቃቄ የሚሻ ውሳኔ (ቁጥጥር)';
      case 'ASTEGNI_SERVICE_STATUS':
        return 'የአገልግሎት ሁኔታ (አስጠኚ)';
      case 'GRADE_BATCH':
        return 'የውጤት ማጽደቂያ (3 ደረጃ)';
      case 'PLAN_APPROVAL':
        return 'የዕቅድ ማጽደቂያ';
      default:
        return type ?? 'ጥያቄ';
    }
  }

  String _statusLabel(String? status) {
    switch (status) {
      case 'PENDING':
        return 'በመጠባበቅ ላይ';
      case 'APPROVED':
        return 'ጸድቋል';
      case 'REJECTED':
        return 'ውድቅ ተደርጓል';
      case 'RETURNED':
        return 'እንዲስተካከል ተመልሷል';
      default:
        return status ?? '';
    }
  }

  Future<void> _castVote(Map<String, dynamic> req, String decision) async {
    String? comment;
    if (decision == 'REJECT' || decision == 'RETURN') {
      final ctrl = TextEditingController();
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(
            decision == 'RETURN' ? 'የማስተካከያ አስተያየት' : 'የውድቅ ምክንያት',
            style: GoogleFonts.notoSerifEthiopic(fontWeight: FontWeight.w700),
          ),
          content: TextField(
            controller: ctrl,
            maxLines: 3,
            decoration: const InputDecoration(
              hintText: 'ምክንያቱን እዚህ ይጻፉ...',
              border: OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('ተወው'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(decision == 'RETURN' ? 'መልስ' : 'ውድቅ አድርግ'),
            ),
          ],
        ),
      );
      if (confirmed != true) return;
      comment = ctrl.text.trim();
    }

    final res = await GovernanceService.voteOnApproval(
      requestId: req['id'] as int,
      decision: decision,
      comment: comment,
    );
    if (!mounted) return;
    final ok = res['success'] == true;
    AdminUxHelpers.showFeedback(
      context,
      message: res['message']?.toString() ?? (ok ? 'ተሳክቷል።' : 'ስህተት ተከስቷል።'),
      isError: !ok,
    );
    if (ok) _loadApprovals();
  }

  Future<void> _showActingChairDialog() async {
    List<dynamic> users = [];
    try {
      users = await UserAdminService.getAllUsers();
    } catch (_) {}
    if (!mounted) return;

    String? selectedUserId;
    DateTime startDate = DateTime.now();
    DateTime endDate = DateTime.now().add(const Duration(days: 7));
    final reasonCtrl = TextEditingController();

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => SafeArea(
          child: Padding(
            padding: EdgeInsets.only(
              left: 20,
              right: 20,
              top: 16,
              bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'ጊዜያዊ የሰብሳቢ ውክልና ጥያቄ (2/3 ድምፅ)',
                    style: GoogleFonts.notoSerifEthiopic(
                      fontSize: 16.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'ሰብሳቢ በማይኖርበት ጊዜ ለም/ሰብሳቢ ጊዜያዊ ውክልና ለመስጠት (ሰብሳቢ፣ ቁጥጥር እና ዋና ጸሐፊ — 2 ከ3 ሲያጸድቁ ተግባራዊ ይሆናል።)',
                    style: GoogleFonts.notoSansEthiopic(fontSize: 12),
                  ),
                  const SizedBox(height: 14),
                  DropdownButtonFormField<String>(
                    initialValue: selectedUserId,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'ተወካይ (ም/ሰብሳቢ) ይምረጡ',
                      border: OutlineInputBorder(),
                    ),
                    items: users
                        .map(
                          (u) => DropdownMenuItem<String>(
                            value: u['id'].toString(),
                            child: Text(
                              u['full_name']?.toString() ?? 'ያልታወቀ',
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (v) => setModalState(() => selectedUserId = v),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          icon: const Icon(Icons.calendar_today_rounded, size: 16),
                          label: Text(
                            'ከ: ${startDate.toIso8601String().split('T').first}',
                            overflow: TextOverflow.ellipsis,
                          ),
                          onPressed: () async {
                            final d = await showDatePicker(
                              context: ctx,
                              initialDate: startDate,
                              firstDate: DateTime.now().subtract(const Duration(days: 1)),
                              lastDate: DateTime.now().add(const Duration(days: 365)),
                            );
                            if (d != null) setModalState(() => startDate = d);
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton.icon(
                          icon: const Icon(Icons.event_rounded, size: 16),
                          label: Text(
                            'እስከ: ${endDate.toIso8601String().split('T').first}',
                            overflow: TextOverflow.ellipsis,
                          ),
                          onPressed: () async {
                            final d = await showDatePicker(
                              context: ctx,
                              initialDate: endDate,
                              firstDate: startDate,
                              lastDate: DateTime.now().add(const Duration(days: 365)),
                            );
                            if (d != null) setModalState(() => endDate = d);
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: reasonCtrl,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      labelText: 'ምክንያት (ለምሳሌ፡ ጉዞ / ፈቃድ)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 18),
                  FilledButton.icon(
                    onPressed: selectedUserId == null
                        ? null
                        : () async {
                            final chosen = users.firstWhere(
                              (u) => u['id'].toString() == selectedUserId,
                              orElse: () => {'full_name': 'ም/ሰብሳቢ'},
                            );
                            final res = await GovernanceService.createApprovalRequest(
                              requestType: 'ACTING_CHAIR',
                              title: 'የሰብሳቢ ውክልና ለ ${chosen['full_name']}',
                              description: reasonCtrl.text.trim(),
                              targetEntityType: 'user',
                              targetEntityId: selectedUserId,
                              payload: {
                                'delegate_user_id': selectedUserId,
                                'starts_at': startDate.toIso8601String().replaceFirst('T', ' ').substring(0, 19),
                                'ends_at': endDate.toIso8601String().replaceFirst('T', ' ').substring(0, 19),
                                'reason': reasonCtrl.text.trim(),
                              },
                            );
                            if (!mounted) return;
                            if (ctx.mounted) Navigator.pop(ctx);
                            final ok = res['success'] == true;
                            AdminUxHelpers.showFeedback(
                              context,
                              message: res['message']?.toString() ?? 'ተልኳል።',
                              isError: !ok,
                            );
                            if (ok) _loadApprovals();
                          },
                    icon: const Icon(Icons.send_rounded, size: 18),
                    label: Text(
                      'የውክልና ጥያቄ ላክ',
                      style: GoogleFonts.notoSansEthiopic(fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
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
    final success = isDark ? AppColors.successDark : AppColors.successLight;
    final warning = isDark ? AppColors.warningDark : AppColors.warningLight;
    final danger = isDark ? AppColors.dangerDark : AppColors.dangerLight;

    final list = _filteredRequests;

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: bg,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: textPrimary),
        title: Text(
          'የማጽደቂያ ጥያቄዎች',
          style: GoogleFonts.notoSerifEthiopic(
            fontWeight: FontWeight.w700,
            fontSize: 18,
            color: textPrimary,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'አድስ',
            onPressed: _loadApprovals,
            icon: Icon(Icons.refresh_rounded, color: textPrimary),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Divider(height: 1, thickness: 1, color: border),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'acting-chair-fab',
        onPressed: _showActingChairDialog,
        backgroundColor: accent,
        foregroundColor: onAccent,
        icon: const Icon(Icons.how_to_vote_rounded),
        label: Text(
          'ጊዜያዊ ውክልና',
          style: GoogleFonts.notoSansEthiopic(fontWeight: FontWeight.w700),
        ),
      ),
      body: Column(
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Row(
              children: _filters.map((f) {
                final selected = _selectedFilter == f.code;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(
                      f.label,
                      style: GoogleFonts.notoSansEthiopic(
                        fontSize: 12.5,
                        fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                        color: selected ? onAccent : textPrimary,
                      ),
                    ),
                    selected: selected,
                    showCheckmark: false,
                    selectedColor: accent,
                    backgroundColor: cardBg,
                    side: BorderSide(color: selected ? accent : border),
                    onSelected: (_) => setState(() => _selectedFilter = f.code),
                  ),
                );
              }).toList(),
            ),
          ),
          Expanded(
            child: _isLoading
                ? Center(child: CircularProgressIndicator(color: accent))
                : list.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.verified_outlined,
                                size: 48, color: textSecondary),
                            const SizedBox(height: 12),
                            Text(
                              'በዚህ ምድብ ምንም የማጽደቂያ ጥያቄ የለም።',
                              style: GoogleFonts.notoSansEthiopic(
                                fontSize: 14,
                                color: textSecondary,
                              ),
                            ),
                          ],
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: _loadApprovals,
                        color: accent,
                        child: Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 680),
                            child: ListView.separated(
                              padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                              itemCount: list.length,
                              separatorBuilder: (_, __) =>
                                  const SizedBox(height: 12),
                              itemBuilder: (context, index) {
                                final req = list[index];
                                final status = req['status']?.toString() ?? 'PENDING';
                                final isPending = status == 'PENDING';
                                final mode = req['approval_mode']?.toString() ?? 'SINGLE';
                                final approveCount = req['approve_count'] ?? 0;
                                final reqMajority = req['required_majority'] ?? 1;
                                final currentStep = req['current_step'] ?? 1;
                                final totalSteps = req['total_steps'] ?? 1;
                                final alreadyVoted = req['already_voted'] == true;

                                final statusColor = status == 'APPROVED'
                                    ? success
                                    : (status == 'PENDING' ? warning : danger);

                                String progressText = '';
                                if (mode == 'QUORUM_2_OF_3') {
                                  progressText = 'ድምፅ፦ $approveCount / 2 (ከ3)';
                                } else if (mode == 'MAJORITY_GT_50') {
                                  progressText = 'ድምፅ፦ $approveCount / $reqMajority (>50% ሥራ አስፈጻሚ)';
                                } else if (mode == 'SEQUENTIAL') {
                                  progressText = 'ደረጃ፦ $currentStep / $totalSteps';
                                }

                                return Container(
                                  padding: const EdgeInsets.all(14),
                                  decoration: BoxDecoration(
                                    color: cardBg,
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
                                              _requestTypeLabel(req['request_type']),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: GoogleFonts.notoSansEthiopic(
                                                fontSize: 11.5,
                                                fontWeight: FontWeight.w700,
                                                color: accent,
                                              ),
                                            ),
                                          ),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 8, vertical: 3),
                                            decoration: BoxDecoration(
                                              color: statusColor.withValues(alpha: 0.14),
                                              borderRadius: BorderRadius.circular(999),
                                            ),
                                            child: Text(
                                              _statusLabel(status),
                                              style: GoogleFonts.notoSansEthiopic(
                                                fontSize: 11,
                                                fontWeight: FontWeight.w700,
                                                color: statusColor,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        req['title']?.toString() ?? '',
                                        style: GoogleFonts.notoSerifEthiopic(
                                          fontSize: 15.5,
                                          fontWeight: FontWeight.w700,
                                          color: textPrimary,
                                        ),
                                      ),
                                      if ((req['description']?.toString() ?? '').isNotEmpty) ...[
                                        const SizedBox(height: 4),
                                        Text(
                                          req['description'].toString(),
                                          style: GoogleFonts.notoSansEthiopic(
                                            fontSize: 13,
                                            color: textSecondary,
                                          ),
                                        ),
                                      ],
                                      const SizedBox(height: 8),
                                      Wrap(
                                        spacing: 12,
                                        runSpacing: 4,
                                        children: [
                                          Text(
                                            'ጠያቂ፦ ${req['initiator_name'] ?? 'አስተዳዳሪ'}',
                                            style: GoogleFonts.notoSansEthiopic(
                                              fontSize: 12,
                                              color: textSecondary,
                                            ),
                                          ),
                                          if (progressText.isNotEmpty)
                                            Text(
                                              progressText,
                                              style: GoogleFonts.notoSansEthiopic(
                                                fontSize: 12,
                                                fontWeight: FontWeight.w700,
                                                color: accent,
                                              ),
                                            ),
                                        ],
                                      ),
                                      if (isPending && !alreadyVoted) ...[
                                        const SizedBox(height: 12),
                                        Row(
                                          children: [
                                            Expanded(
                                              child: FilledButton.icon(
                                                onPressed: () => _castVote(req, 'APPROVE'),
                                                icon: const Icon(Icons.check_rounded, size: 17),
                                                label: Text(
                                                  'አጽድቅ',
                                                  style: GoogleFonts.notoSansEthiopic(
                                                      fontWeight: FontWeight.w700),
                                                ),
                                                style: FilledButton.styleFrom(
                                                  backgroundColor: success,
                                                  foregroundColor: isDark
                                                      ? AppColors.darkOnPrimary
                                                      : Colors.white,
                                                ),
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            OutlinedButton(
                                              onPressed: () => _castVote(req, 'RETURN'),
                                              style: OutlinedButton.styleFrom(
                                                foregroundColor: warning,
                                                side: BorderSide(color: warning),
                                              ),
                                              child: Text('መልስ',
                                                  style: GoogleFonts.notoSansEthiopic(
                                                      fontWeight: FontWeight.w600)),
                                            ),
                                            const SizedBox(width: 8),
                                            OutlinedButton(
                                              onPressed: () => _castVote(req, 'REJECT'),
                                              style: OutlinedButton.styleFrom(
                                                foregroundColor: danger,
                                                side: BorderSide(color: danger),
                                              ),
                                              child: Text('ውድቅ',
                                                  style: GoogleFonts.notoSansEthiopic(
                                                      fontWeight: FontWeight.w600)),
                                            ),
                                          ],
                                        ),
                                      ] else if (isPending && alreadyVoted) ...[
                                        const SizedBox(height: 8),
                                        Text(
                                          'ድምፅዎን ሰጥተዋል — የተቀሩት አጽዳቂዎች በመጠባበቅ ላይ ናቸው።',
                                          style: GoogleFonts.notoSansEthiopic(
                                            fontSize: 12,
                                            color: success,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                      ),
          ),
        ],
      ),
    );
  }
}
