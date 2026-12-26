import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../data/app_state.dart';
import '../../data/tickets.dart';
import 'admin_header.dart';

/// Admin 04 · QR Validation Audit Logs (UC-22) & Ticket Refund Management (UC-24).
class AdminLogsScreen extends StatefulWidget {
  const AdminLogsScreen({super.key});

  @override
  State<AdminLogsScreen> createState() => _AdminLogsScreenState();
}

class _AdminLogsScreenState extends State<AdminLogsScreen> {
  int _tab = 0;
  ScanStatus? _scanFilter;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppState.instance,
      builder: (context, _) {
        final state = AppState.instance;
        final filteredLogs = _scanFilter == null
            ? state.scanLogs
            : state.scanLogs.where((l) => l.status == _scanFilter).toList();

        return Scaffold(
          backgroundColor: AppColors.alabaster,
          body: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const AdminHeader(
                  title: 'QR Logs & Refunds',
                  subtitle: 'Monitor port scans (UC-22) & refunds (UC-24)',
                ),
                Transform.translate(
                  offset: const Offset(0, -20),
                  child: Container(
                    decoration: const BoxDecoration(
                      color: AppColors.alabaster,
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(AppTheme.radiusSheet),
                      ),
                    ),
                    padding:
                        const EdgeInsets.fromLTRB(Sp.lg, Sp.xl, Sp.lg, Sp.lg),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Toggle
                        Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: AppColors.white,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Row(
                            children: [
                              _segBtn('QR Audit Logs', 0),
                              _segBtn('Refunds (${state.tickets.length})', 1),
                            ],
                          ),
                        ),
                        const SizedBox(height: Sp.lg),
                        if (_tab == 0)
                          _buildAuditTab(state, filteredLogs)
                        else
                          _buildRefundsTab(context, state),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _segBtn(String label, int idx) {
    final active = _tab == idx;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _tab = idx),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: active ? AppColors.marineSlate : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: AppText.body(
              12.5,
              weight: FontWeight.w700,
              color: active ? AppColors.white : AppColors.textMuted,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAuditTab(AppState state, List<ScanLogEntry> logs) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Filter chips
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _filterChip('All (${state.scanLogs.length})', null),
              const SizedBox(width: Sp.sm),
              _filterChip('Valid', ScanStatus.valid),
              const SizedBox(width: Sp.sm),
              _filterChip('Duplicate / Used', ScanStatus.used),
              const SizedBox(width: Sp.sm),
              _filterChip('Invalid', ScanStatus.invalid),
            ],
          ),
        ),
        const SizedBox(height: Sp.md),
        for (final log in logs) ...[
          AdminCard(
            padding: const EdgeInsets.all(Sp.md),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(log.visitorName, style: AppText.display(14)),
                      const SizedBox(height: 2),
                      Text(
                        '${log.ticketId} · ${log.categoryLabel} · ${log.groupSizeLabel}',
                        style: AppText.body(11.5, color: AppColors.textMuted),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    _scanBadge(log.status),
                    const SizedBox(height: 4),
                    Text(
                      '${log.timeWita} WITA',
                      style: AppText.body(11, color: AppColors.textSubtle),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: Sp.sm),
        ],
      ],
    );
  }

  Widget _buildRefundsTab(BuildContext context, AppState state) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final t in state.tickets) ...[
          AdminCard(
            padding: const EdgeInsets.all(Sp.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(t.leadVisitor, style: AppText.display(14.5)),
                    ),
                    Text(formatIdr(t.totalPaid), style: AppText.display(14)),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  '${t.id} · ${t.visitDateLabel} · ${t.categoryLabel}',
                  style: AppText.body(11.5, color: AppColors.textMuted),
                ),
                const SizedBox(height: Sp.sm),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _ticketBadge(t.status),
                    if (t.status == TicketStatus.valid)
                      OutlinedButton(
                        onPressed: () => _confirmRefund(context, t),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.invalid,
                          side: const BorderSide(color: AppColors.invalid),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 6),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: Text(
                          'Process Refund',
                          style: AppText.body(11.5,
                              color: AppColors.invalid,
                              weight: FontWeight.w700),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: Sp.sm),
        ],
      ],
    );
  }

  Widget _filterChip(String label, ScanStatus? status) {
    final active = _scanFilter == status;
    return GestureDetector(
      onTap: () => setState(() => _scanFilter = status),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: active ? AppColors.marineSlate : AppColors.white,
          borderRadius: BorderRadius.circular(AppTheme.radiusPill),
          border: Border.all(
            color: active ? AppColors.marineSlate : AppColors.border,
          ),
        ),
        child: Text(
          label,
          style: AppText.body(
            12,
            weight: FontWeight.w600,
            color: active ? AppColors.white : AppColors.textSlate,
          ),
        ),
      ),
    );
  }

  Widget _scanBadge(ScanStatus status) {
    return switch (status) {
      ScanStatus.valid => const AdminBadge(
          label: 'VALID',
          textColor: AppColors.valid,
          bgColor: AppColors.validBg,
        ),
      ScanStatus.used => const AdminBadge(
          label: 'USED',
          textColor: AppColors.warning,
          bgColor: AppColors.warningBg,
        ),
      ScanStatus.invalid => const AdminBadge(
          label: 'INVALID',
          textColor: AppColors.invalid,
          bgColor: AppColors.invalidBg,
        ),
    };
  }

  Widget _ticketBadge(TicketStatus status) {
    return switch (status) {
      TicketStatus.valid => const AdminBadge(
          label: 'VALID',
          textColor: AppColors.valid,
          bgColor: AppColors.validBg,
        ),
      TicketStatus.used => const AdminBadge(
          label: 'USED',
          textColor: AppColors.textSlate,
          bgColor: AppColors.mistNeutral,
        ),
      TicketStatus.refunded => const AdminBadge(
          label: 'REFUNDED',
          textColor: AppColors.warning,
          bgColor: AppColors.warningBg,
        ),
    };
  }

  Future<void> _confirmRefund(
      BuildContext context, RetributionTicket ticket) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTheme.radiusCard),
        ),
        title: Text('Process refund for ${ticket.id}?',
            style: AppText.display(16)),
        content: Text(
          'This will mark the ticket (${formatIdr(ticket.totalPaid)}) as Refunded in both the Admin Portal and Tourist Tickets tab.',
          style: AppText.body(13, color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text('Cancel',
                style: AppText.body(13, color: AppColors.textMuted)),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(
              'Confirm Refund',
              style: AppText.body(13,
                  color: AppColors.invalid, weight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
    if (ok == true) {
      AppState.instance.processRefund(ticket.id);
    }
  }
}
