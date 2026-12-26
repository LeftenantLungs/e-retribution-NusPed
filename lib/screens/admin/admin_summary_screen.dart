import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../components/app_icon.dart';
import '../../data/app_state.dart';
import '../../data/tickets.dart';
import 'admin_header.dart';

/// Admin 01 · Executive Summary & Report Export (UC-16, UC-17).
class AdminSummaryScreen extends StatelessWidget {
  const AdminSummaryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppState.instance,
      builder: (context, _) {
        final state = AppState.instance;
        final nonRefunded = state.tickets
            .where((t) => t.status != TicketStatus.refunded)
            .toList();
        final sampleRev =
            nonRefunded.fold<int>(0, (sum, t) => sum + t.totalPaid);
        final totalRevenue = 42850000 + sampleRev;
        final totalVisitors =
            1842 + nonRefunded.fold<int>(0, (sum, t) => sum + t.totalVisitors);
        final activeCount = state.activeTickets.length;
        final foreignCount = nonRefunded
            .where((t) => t.category == VisitorCategory.foreign)
            .length;
        final foreignShare = nonRefunded.isEmpty
            ? 0.68
            : (foreignCount / nonRefunded.length).clamp(0.15, 0.9);

        return Scaffold(
          backgroundColor: AppColors.alabaster,
          body: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const AdminHeader(
                  title: 'Executive Summary',
                  subtitle: 'Klungkung Tourism Office · November 2026',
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
                    padding: const EdgeInsets.fromLTRB(Sp.lg, Sp.xl, Sp.lg, Sp.lg),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // 2x2 KPI Grid sized for mobile phones
                        Row(
                          children: [
                            Expanded(
                              child: _KpiTile(
                                label: 'MONTHLY REVENUE',
                                value: formatIdr(totalRevenue),
                                delta: '+12.4% vs Oct',
                                positive: true,
                              ),
                            ),
                            const SizedBox(width: Sp.md),
                            Expanded(
                              child: _KpiTile(
                                label: 'TOTAL VISITORS',
                                value: '$totalVisitors',
                                delta: 'Active passes: $activeCount',
                                positive: true,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: Sp.md),
                        Row(
                          children: [
                            Expanded(
                              child: _KpiTile(
                                label: 'PORT CHECK-INS',
                                value: '${state.officerCheckedInCount}',
                                delta: 'Toya Pakeh & Banjar Nyuh',
                                positive: true,
                              ),
                            ),
                            const SizedBox(width: Sp.md),
                            Expanded(
                              child: _KpiTile(
                                label: 'FLAGGED SCANS',
                                value:
                                    '${state.officerUsedCount + state.officerInvalidCount}',
                                delta:
                                    '${state.officerUsedCount} duplicate · ${state.officerInvalidCount} invalid',
                                positive: false,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: Sp.lg),

                        // Visitor Split Card
                        AdminCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Visitor Category Mix',
                                style: AppText.display(15),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Share of Foreign vs. Domestic retribution passes',
                                style: AppText.body(12,
                                    color: AppColors.textMuted),
                              ),
                              const SizedBox(height: Sp.md),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: SizedBox(
                                  height: 12,
                                  child: Row(
                                    children: [
                                      Expanded(
                                        flex: (foreignShare * 100).round(),
                                        child: Container(
                                            color: AppColors.marineSlate),
                                      ),
                                      Expanded(
                                        flex:
                                            ((1 - foreignShare) * 100).round(),
                                        child: Container(
                                            color: AppColors.heroAccent),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(height: Sp.sm),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'Foreign ${(foreignShare * 100).round()}%',
                                    style: AppText.body(12,
                                        color: AppColors.marineSlate,
                                        weight: FontWeight.w700),
                                  ),
                                  Text(
                                    'Domestic ${100 - (foreignShare * 100).round()}%',
                                    style: AppText.body(12,
                                        color: AppColors.textSecondary,
                                        weight: FontWeight.w600),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: Sp.lg),

                        // Export Reports Card (UC-17)
                        AdminCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const AppSvgIcon('download',
                                      size: 18, color: AppColors.marineSlate),
                                  const SizedBox(width: Sp.sm),
                                  Text(
                                    'Export Official Reports (UC-17)',
                                    style: AppText.display(15),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Generate financial & visitor summaries for Dinas Pariwisata Klungkung.',
                                style: AppText.body(12,
                                    color: AppColors.textMuted),
                              ),
                              const SizedBox(height: Sp.md),
                              Row(
                                children: [
                                  Expanded(
                                    child: ElevatedButton.icon(
                                      onPressed: () =>
                                          _exportReport(context, 'PDF'),
                                      icon: const AppSvgIcon('download',
                                          size: 16, color: AppColors.white),
                                      label: const Text('Export PDF'),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: AppColors.marineSlate,
                                        foregroundColor: AppColors.white,
                                        padding: const EdgeInsets.symmetric(
                                            vertical: 12),
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(12),
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: Sp.sm),
                                  Expanded(
                                    child: OutlinedButton.icon(
                                      onPressed: () =>
                                          _exportReport(context, 'Excel (.xlsx)'),
                                      icon: const AppSvgIcon('list',
                                          size: 16,
                                          color: AppColors.marineSlate),
                                      label: const Text('Export Excel'),
                                      style: OutlinedButton.styleFrom(
                                        foregroundColor: AppColors.marineSlate,
                                        side: const BorderSide(
                                            color: AppColors.marineSlate),
                                        padding: const EdgeInsets.symmetric(
                                            vertical: 12),
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(12),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: Sp.lg),

                        // Recent Transactions
                        Text(
                          'Recent Transactions',
                          style: AppText.display(15),
                        ),
                        const SizedBox(height: Sp.sm),
                        for (final t in state.tickets.take(4)) ...[
                          AdminCard(
                            padding: const EdgeInsets.all(Sp.md),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        t.leadVisitor,
                                        style: AppText.display(14),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        '${t.id} · ${t.categoryLabel} · ${t.totalVisitors} pax',
                                        style: AppText.body(11.5,
                                            color: AppColors.textMuted),
                                      ),
                                    ],
                                  ),
                                ),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(
                                      formatIdr(t.totalPaid),
                                      style: AppText.display(13.5),
                                    ),
                                    const SizedBox(height: 4),
                                    _ticketStatusBadge(t.status),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: Sp.sm),
                        ],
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

  Widget _ticketStatusBadge(TicketStatus status) {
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

  void _exportReport(BuildContext context, String format) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: AppColors.marineSlate,
        content: Text(
          'Exported Klungkung_Retribution_Nov2026 ($format) · Demo preview',
          style: AppText.body(12.5, color: AppColors.white),
        ),
      ),
    );
  }
}

class _KpiTile extends StatelessWidget {
  const _KpiTile({
    required this.label,
    required this.value,
    required this.delta,
    required this.positive,
  });

  final String label;
  final String value;
  final String delta;
  final bool positive;

  @override
  Widget build(BuildContext context) {
    return AdminCard(
      padding: const EdgeInsets.all(Sp.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppText.body(
              10,
              color: AppColors.textMuted,
              weight: FontWeight.w700,
              letterSpacing: 0.7,
            ),
          ),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: AppText.display(18, color: AppColors.textPrimary),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            delta,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppText.body(
              11,
              color: positive ? AppColors.valid : AppColors.warning,
              weight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
