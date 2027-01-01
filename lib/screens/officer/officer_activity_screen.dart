import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme.dart';
import '../../components/app_icon.dart';
import '../../data/app_state.dart';
import '../../data/tickets.dart';
import '../../services/qr_validation_service.dart';
import 'officer_scanner_screen.dart';

/// Officer Scan Activity & Checkpoint Logs (UC-15, UC-16 — synced with FastAPI).
class OfficerActivityScreen extends StatefulWidget {
  const OfficerActivityScreen({super.key});

  @override
  State<OfficerActivityScreen> createState() => _OfficerActivityScreenState();
}

class _OfficerActivityScreenState extends State<OfficerActivityScreen> {
  static const _statusFilters = ['All statuses', 'Valid', 'Used', 'Invalid'];
  int _statusFilterIndex = 0;
  String _query = '';
  OfficerScanSummary? _serverSummary;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _refreshLogs();
  }

  Future<void> _refreshLogs() async {
    if (_loading) return;
    setState(() => _loading = true);
    final summary = await QrValidationService.instance.fetchScanLogs();
    if (!mounted) return;
    setState(() {
      _serverSummary = summary;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = AppState.instance;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
      ),
      child: Scaffold(
        backgroundColor: AppColors.inkAbyss,
        body: ListenableBuilder(
          listenable: state,
          builder: (context, _) {
            final statusFilter = _statusFilters[_statusFilterIndex];
            final q = _query.trim().toLowerCase();
            final sourceLogs = state.scanLogs;
            final checkedInCount = state.officerCheckedInCount;
            final usedCount = state.officerUsedCount;
            final invalidCount = state.officerInvalidCount;
            final isLiveServer = _serverSummary?.fromServer ?? false;

            final filtered = sourceLogs.where((log) {
              final matchesStatus = statusFilter == 'All statuses' ||
                  (statusFilter == 'Valid' && log.status == ScanStatus.valid) ||
                  (statusFilter == 'Used' && log.status == ScanStatus.used) ||
                  (statusFilter == 'Invalid' &&
                      log.status == ScanStatus.invalid);
              final matchesQ = q.isEmpty ||
                  log.visitorName.toLowerCase().contains(q) ||
                  log.ticketId.toLowerCase().contains(q);
              return matchesStatus && matchesQ;
            }).toList();

            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SafeArea(
                  bottom: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(Sp.xl, 12, Sp.xl, 18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Scan Activity',
                                  style: AppText.display(
                                    24,
                                    color: AppColors.white,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Banjar Nyuh Port · Officer Wayan',
                                  style: AppText.body(
                                    12,
                                    color: AppColors.heroMuted,
                                    weight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                            OfficerLogoutPill(
                              onTap: () => context.go('/signin'),
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),

                        // 3 Dark Glass KPI Pills
                        Row(
                          children: [
                            _DarkKpiCard(
                              value: '$checkedInCount',
                              label: 'Checked In',
                            ),
                            const SizedBox(width: 10),
                            _DarkKpiCard(
                              value: '$usedCount',
                              label: 'Already Used',
                            ),
                            const SizedBox(width: 10),
                            _DarkKpiCard(
                              value: '$invalidCount',
                              label: 'Invalid',
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),

                // White Sheet
                Expanded(
                  child: Container(
                    decoration: const BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(AppTheme.radiusSheet),
                      ),
                    ),
                    child: SingleChildScrollView(
                      padding:
                          const EdgeInsets.fromLTRB(Sp.xl, 20, Sp.xl, Sp.xl),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Filter Row + Export
                          Row(
                            children: [
                              Container(
                                height: 30,
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 14),
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: AppColors.marineSlate,
                                  borderRadius: BorderRadius.circular(15),
                                ),
                                child: Text(
                                  'Current Shift',
                                  style: AppText.body(
                                    11,
                                    color: AppColors.white,
                                    weight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              GestureDetector(
                                onTap: () => setState(() {
                                  _statusFilterIndex =
                                      (_statusFilterIndex + 1) %
                                          _statusFilters.length;
                                }),
                                child: Container(
                                  height: 30,
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 14),
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: AppColors.mistNeutral,
                                    borderRadius: BorderRadius.circular(15),
                                  ),
                                  child: Text(
                                    statusFilter,
                                    style: AppText.body(
                                      11,
                                      color: AppColors.textSlate,
                                      weight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ),
                              const Spacer(),
                              GestureDetector(
                                onTap: () {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'Scan log exported (BanjarNyuh_ShiftLog.csv).',
                                      ),
                                    ),
                                  );
                                },
                                child: Text(
                                  'Export',
                                  style: AppText.body(
                                    12,
                                    color: AppColors.coastalAccent,
                                    weight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 14),

                          // Search Input
                          TextField(
                            onChanged: (v) => setState(() => _query = v),
                            style: AppText.body(
                              12,
                              color: AppColors.textPrimary,
                            ),
                            decoration: InputDecoration(
                              hintText: 'Search ticket ID or visitor...',
                              hintStyle: AppText.body(
                                12,
                                color: AppColors.textMuted,
                              ),
                              isDense: true,
                              contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 12),
                              prefixIcon: const Padding(
                                padding: EdgeInsets.only(left: 14, right: 8),
                                child: AppSvgIcon(
                                  'search',
                                  size: 16,
                                  color: AppColors.textMuted,
                                ),
                              ),
                              prefixIconConstraints: const BoxConstraints(
                                  minWidth: 38, minHeight: 42),
                            ),
                          ),

                          const SizedBox(height: 14),

                          for (final log in filtered) ...[
                            _ScanLogRow(
                              entry: log,
                              onTap: () => _showScanDetailSheet(context, log),
                            ),
                            const SizedBox(height: 8),
                          ],

                          if (filtered.isEmpty)
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 28),
                              child: Text(
                                'No scan records match your filter.',
                                textAlign: TextAlign.center,
                                style: AppText.body(
                                  12,
                                  color: AppColors.textMuted,
                                ),
                              ),
                            ),

                          const SizedBox(height: 14),
                          GestureDetector(
                            onTap: _refreshLogs,
                            child: Text(
                              isLiveServer
                                  ? 'Live FastAPI Server · Tap to refresh · WITA (UTC+8)'
                                  : 'Local Demo Cache · Tap to sync with server · WITA (UTC+8)',
                              textAlign: TextAlign.center,
                              style:
                                  AppText.body(11, color: AppColors.textMuted),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _DarkKpiCard extends StatelessWidget {
  const _DarkKpiCard({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
        decoration: BoxDecoration(
          color: AppColors.harborCard,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.harborCardBorder),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              value,
              style: AppText.display(22, color: AppColors.white),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: AppText.body(
                10,
                color: AppColors.heroMuted,
                weight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ScanLogRow extends StatelessWidget {
  const _ScanLogRow({required this.entry, required this.onTap});

  final ScanLogEntry entry;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final (String label, Color bg, Color fg) = switch (entry.status) {
      ScanStatus.valid => ('Valid', AppColors.validBg, AppColors.valid),
      ScanStatus.used => ('Used', AppColors.warningBg, AppColors.warning),
      ScanStatus.invalid => ('Invalid', AppColors.invalidBg, AppColors.invalid),
    };

    return GestureDetector(
      onTap: onTap,
      child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.visitorName,
                  style: AppText.display(13, color: AppColors.textPrimary),
                ),
                const SizedBox(height: 4),
                Text(
                  entry.subtitle,
                  style: AppText.body(11, color: AppColors.textMuted),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                entry.timeWita,
                style: AppText.body(
                  11,
                  color: AppColors.textMuted,
                  weight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 5),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                decoration: BoxDecoration(
                  color: bg,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  label,
                  style: AppText.body(
                    10,
                    color: fg,
                    weight: FontWeight.w700,
                  ),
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

void _showScanDetailSheet(BuildContext context, ScanLogEntry entry) {
  final (String label, Color bg, Color fg) = switch (entry.status) {
    ScanStatus.valid => ('VALID', AppColors.validBg, AppColors.valid),
    ScanStatus.used => ('ALREADY USED', AppColors.warningBg, AppColors.warning),
    ScanStatus.invalid => ('INVALID', AppColors.invalidBg, AppColors.invalid),
  };

  showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (ctx) => Container(
      padding: const EdgeInsets.fromLTRB(Sp.xl, 12, Sp.xl, Sp.xl),
      decoration: const BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppTheme.radiusSheet),
        ),
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 42,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.borderStrong,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Scan Record Details',
                    style: AppText.display(18, color: AppColors.textPrimary),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: bg,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      label,
                      style: AppText.body(
                        10,
                        color: fg,
                        weight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.alabaster,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  children: [
                    for (final row in [
                      ('Ticket ID', entry.ticketId),
                      ('Visitor', entry.visitorName),
                      ('Category', entry.categoryLabel),
                      ('Group / Outcome', entry.groupSizeLabel),
                      ('Scan Time', '${entry.timeWita} WITA'),
                      ('Checkpoint', 'Banjar Nyuh Port · Officer Wayan'),
                    ]) ...[
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 5),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              row.$1,
                              style: AppText.body(12, color: AppColors.textMuted),
                            ),
                            const SizedBox(width: 10),
                            Flexible(
                              child: Text(
                                row.$2,
                                textAlign: TextAlign.right,
                                style: AppText.body(
                                  12,
                                  color: AppColors.textPrimary,
                                  weight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
