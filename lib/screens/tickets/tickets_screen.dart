import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../app/theme.dart';
import '../../components/app_icon.dart';
import '../../components/primary_button.dart';
import '../../data/app_state.dart';
import '../../data/tickets.dart';
import '../../services/qr_validation_service.dart';

/// Screens 10 (My Digital Ticket — UC-08) & 11 (Transaction History — UC-09).
class TicketsScreen extends StatefulWidget {
  const TicketsScreen({super.key});

  @override
  State<TicketsScreen> createState() => _TicketsScreenState();
}

class _TicketsScreenState extends State<TicketsScreen> {
  int _tabIndex = 0; // 0 = Active (Screen 10), 1 = History (Screen 11)
  int _activeTicketIndex = 0;
  String _expandedHistoryId = 'NP-261112-0318';

  @override
  void initState() {
    super.initState();
    _syncActiveTickets();
  }

  Future<void> _syncActiveTickets() async {
    for (final t in List<RetributionTicket>.from(AppState.instance.activeTickets)) {
      QrValidationService.instance.syncTicketStatus(t.id);
      final exists = await QrValidationService.instance.hasOfflinePass(t.id);
      if (exists && !t.savedOffline) {
        AppState.instance.toggleOfflineSaved(t.id);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = AppState.instance;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
      ),
      child: ListenableBuilder(
        listenable: state,
        builder: (context, _) {
          final active = state.activeTickets;
          final past = state.pastTickets;

          return Scaffold(
            backgroundColor: AppColors.inkAbyss,
            body: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: [0.0, 0.5, 1.0],
                  colors: [
                    AppColors.inkAbyss,
                    AppColors.inkMid,
                    AppColors.inkDeep,
                  ],
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SafeArea(
                    bottom: false,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(Sp.xl, 10, Sp.xl, 18),
                      child: Column(
                        children: [
                          const BrandCenterWordmark(),
                          const SizedBox(height: 14),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  _tabIndex == 0 ? 'My Ticket' : 'My Tickets',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppText.display(
                                    24,
                                    color: AppColors.white,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              // Dark Segmented Toggle (Active | History)
                              Container(
                                height: 32,
                                padding: const EdgeInsets.all(3),
                                decoration: BoxDecoration(
                                  color: AppColors.harborSlate,
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                      color: AppColors.harborBorder),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    _DarkSegPill(
                                      label: 'Active (${active.length})',
                                      selected: _tabIndex == 0,
                                      onTap: () =>
                                          setState(() => _tabIndex = 0),
                                    ),
                                    _DarkSegPill(
                                      label: 'History',
                                      selected: _tabIndex == 1,
                                      onTap: () =>
                                          setState(() => _tabIndex = 1),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  Expanded(
                    child: _tabIndex == 0
                        ? _buildActiveTicketTab(context, active, state)
                        : _buildHistoryTab(context, past),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  // Screen 10 · Perforated Digital Ticket Pass
  Widget _buildActiveTicketTab(
    BuildContext context,
    List<RetributionTicket> active,
    AppState state,
  ) {
    if (active.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(Sp.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'No active island pass',
                style: AppText.display(18, color: AppColors.white),
              ),
              const SizedBox(height: 8),
              Text(
                'Book your official Nusa Penida pass to get your digital QR ticket.',
                textAlign: TextAlign.center,
                style: AppText.body(13, color: AppColors.heroMuted),
              ),
              const SizedBox(height: 20),
              PrimaryButton(
                text: 'Book Island Pass',
                onPressed: () => context.go('/book'),
              ),
            ],
          ),
        ),
      );
    }

    final safeIdx = _activeTicketIndex.clamp(0, active.length - 1);
    final ticket = active[safeIdx];

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(Sp.xl, 4, Sp.xl, Sp.xl),
      child: Column(
        children: [
          if (active.length > 1) ...[
            SizedBox(
              height: 34,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: active.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (ctx, i) {
                  final selected = i == safeIdx;
                  return GestureDetector(
                    onTap: () => setState(() => _activeTicketIndex = i),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: selected
                            ? AppColors.white
                            : AppColors.harborSlate,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: selected
                              ? AppColors.white
                              : AppColors.harborBorder,
                        ),
                      ),
                      child: Text(
                        active[i].id,
                        style: AppText.body(
                          11,
                          color: selected
                              ? AppColors.inkAbyss
                              : AppColors.heroTint,
                          weight: FontWeight.w600,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 12),
          ],
          // Perforated Boarding Pass Card
          Container(
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.35),
                  blurRadius: 32,
                  offset: const Offset(0, 14),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Top Kelingking Photo Header
                  SizedBox(
                    height: 168,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Image.asset(
                          'assets/images/kelingking_beach.jpg',
                          fit: BoxFit.cover,
                        ),
                        const DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Color(0x590B1A22),
                                Color(0xEB0B1A22),
                              ],
                            ),
                          ),
                        ),
                        Positioned(
                          top: 16,
                          right: 16,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 5),
                            decoration: BoxDecoration(
                              color: AppColors.validBg,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              'VALID',
                              style: AppText.body(
                                10,
                                color: AppColors.valid,
                                weight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                        Positioned(
                          left: 20,
                          right: 20,
                          bottom: 16,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Nusa Penida Island Pass',
                                style: AppText.display(
                                  20,
                                  color: AppColors.white,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${ticket.visitDateLabel}  ·  Official Entry',
                                style: AppText.body(
                                  12,
                                  color: AppColors.heroTint,
                                  weight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${ticket.leadVisitor}  ·  Dinas Pariwisata Klungkung',
                                style: AppText.body(
                                  11,
                                  color: AppColors.heroAccent,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Perforated Dashed Divider + Semicircular Cutouts
                  SizedBox(
                    height: 28,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 22),
                          child: CustomPaint(
                            size: const Size(double.infinity, 2),
                            painter: _DashedLinePainter(),
                          ),
                        ),
                        Positioned(
                          left: -12,
                          child: Container(
                            width: 24,
                            height: 24,
                            decoration: const BoxDecoration(
                              color: Color(0xFF102430),
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                        Positioned(
                          right: -12,
                          child: Container(
                            width: 24,
                            height: 24,
                            decoration: const BoxDecoration(
                              color: Color(0xFF102430),
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Real Scannable QR Code Matrix (EC Level H) with Figma Corner Scan Brackets
                  Center(
                    child: SizedBox(
                      width: 196,
                      height: 196,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          SvgPicture.string(_kScanBracketsSvg,
                              width: 196, height: 196),
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: AppColors.white,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: QrImageView(
                              data: ticket.id,
                              version: QrVersions.auto,
                              size: 146,
                              errorCorrectionLevel: QrErrorCorrectLevel.H,
                              eyeStyle: const QrEyeStyle(
                                eyeShape: QrEyeShape.square,
                                color: AppColors.inkAbyss,
                              ),
                              dataModuleStyle: const QrDataModuleStyle(
                                dataModuleShape: QrDataModuleShape.square,
                                color: AppColors.inkAbyss,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 12),
                  Text(
                    ticket.id,
                    textAlign: TextAlign.center,
                    style: AppText.display(
                      16,
                      color: AppColors.textPrimary,
                      letterSpacing: 1.0,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Show this pass to the port officer upon arrival',
                    textAlign: TextAlign.center,
                    style: AppText.body(11, color: AppColors.textMuted),
                  ),

                  // 3-Column Metadata Strip
                  Padding(
                    padding: const EdgeInsets.all(14),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      decoration: BoxDecoration(
                        color: AppColors.alabaster,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Row(
                        children: [
                          _MetaCol(
                              label: 'Category', value: ticket.categoryLabel),
                          _MetaCol(
                              label: 'Visitors', value: ticket.compactVisitors),
                          _MetaCol(
                              label: 'Visit Date',
                              value: ticket.shortDateLabel),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Save Ticket for Offline Use Pill Button (UC-08)
          SecondaryPillButton(
            text: ticket.savedOffline
                ? 'Saved for Offline Use'
                : 'Save Ticket for Offline Use',
            leadingSvgIcon: ticket.savedOffline ? 'check' : 'download',
            backgroundColor:
                ticket.savedOffline ? AppColors.validBg : AppColors.mistNeutral,
            foregroundColor:
                ticket.savedOffline ? AppColors.valid : AppColors.marineSlate,
            borderColor: null,
            onPressed: () async {
              final willSave = !ticket.savedOffline;
              state.toggleOfflineSaved(ticket.id);
              if (willSave) {
                await QrValidationService.instance.saveOfflinePass(ticket);
              } else {
                await QrValidationService.instance.removeOfflinePass(ticket.id);
              }
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    willSave
                        ? 'Pass ${ticket.id} saved locally for offline port access.'
                        : 'Removed offline copy of ${ticket.id}.',
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  // Screen 11 · Transaction History with Expandable Read-Only Pass Details
  Widget _buildHistoryTab(
      BuildContext context, List<RetributionTicket> pastTickets) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppTheme.radiusSheet),
        ),
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(Sp.xl, 22, Sp.xl, Sp.xl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'TRANSACTION HISTORY · 2026',
              style: AppText.body(
                11,
                color: AppColors.textMuted,
                weight: FontWeight.w600,
                letterSpacing: 0.9,
              ),
            ),
            const SizedBox(height: 14),
            for (final t in pastTickets) ...[
              _HistoryCard(
                ticket: t,
                expanded: _expandedHistoryId == t.id,
                onTap: () => setState(() {
                  _expandedHistoryId = _expandedHistoryId == t.id ? '' : t.id;
                }),
              ),
              const SizedBox(height: 12),
            ],
            const SizedBox(height: 6),
            // Support Card
            GestureDetector(
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'Dinas Pariwisata Klungkung Support: +62 366 21244',
                    ),
                  ),
                );
              },
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
                decoration: BoxDecoration(
                  color: AppColors.alabaster,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Need help with a payment or refund?',
                      style: AppText.body(
                        12,
                        color: AppColors.textPrimary,
                        weight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'Contact Dinas Pariwisata Klungkung Support →',
                      style: AppText.body(
                        11,
                        color: AppColors.coastalAccent,
                        weight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DarkSegPill extends StatelessWidget {
  const _DarkSegPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 12),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? AppColors.heroText : Colors.transparent,
          borderRadius: BorderRadius.circular(13),
        ),
        child: Text(
          label,
          style: AppText.body(
            11,
            color: selected ? AppColors.marineSlate : AppColors.heroMuted,
            weight: selected ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
      ),
    );
  }
}

class _MetaCol extends StatelessWidget {
  const _MetaCol({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(
            label,
            style: AppText.body(
              11,
              color: AppColors.textMuted,
              weight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: AppText.display(16, color: AppColors.marineSlate),
          ),
        ],
      ),
    );
  }
}

class _HistoryCard extends StatelessWidget {
  const _HistoryCard({
    required this.ticket,
    required this.expanded,
    required this.onTap,
  });

  final RetributionTicket ticket;
  final bool expanded;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isRefunded = ticket.status == TicketStatus.refunded;
    final badgeBg = isRefunded ? AppColors.warningBg : AppColors.mistNeutral;
    final badgeFg = isRefunded ? AppColors.warning : AppColors.textSecondary;
    final badgeText = isRefunded ? 'Refunded' : 'Used';

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(AppTheme.radiusCard),
          border: Border.all(
            color: expanded ? AppColors.borderStrong : AppColors.border,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  ticket.visitDateLabel,
                  style: AppText.body(
                    12,
                    color: AppColors.textMuted,
                    weight: FontWeight.w500,
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                  decoration: BoxDecoration(
                    color: badgeBg,
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Text(
                    badgeText,
                    style: AppText.body(
                      10,
                      color: badgeFg,
                      weight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              ticket.id,
              style: AppText.display(15, color: AppColors.textPrimary),
            ),
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    ticket.visitorSummary,
                    style: AppText.body(12, color: AppColors.textSecondary),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  formatIdr(ticket.totalPaid),
                  style: AppText.display(14, color: AppColors.marineSlate),
                ),
              ],
            ),
            if (expanded) ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.alabaster,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'READ-ONLY PASS DETAIL',
                      style: AppText.body(
                        9,
                        color: AppColors.textMuted,
                        weight: FontWeight.w600,
                        letterSpacing: 0.8,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      'Checked in: ${ticket.checkedInAt ?? 'Toya Pakeh · 09:41 WITA'}',
                      style: AppText.body(
                        11,
                        color: AppColors.textSlate,
                        weight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'Paid via ${ticket.paymentMethod} · ${ticket.verifiedBy ?? 'Officer Wayan'} verified',
                      style: AppText.body(11, color: AppColors.textMuted),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _DashedLinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.borderStrong
      ..strokeWidth = 1.5;
    double x = 0;
    const dash = 6.0;
    const gap = 5.0;
    while (x < size.width) {
      canvas.drawLine(Offset(x, 0), Offset(x + dash, 0), paint);
      x += dash + gap;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

const String _kScanBracketsSvg = '''
<svg width="188" height="188" viewBox="0 0 188 188" fill="none" xmlns="http://www.w3.org/2000/svg">
  <path d="M4 26V12C4 7.58 7.58 4 12 4H26" stroke="#0F2D3D" stroke-width="3" stroke-linecap="round"/>
  <path d="M162 4H176C180.42 4 184 7.58 184 12V26" stroke="#0F2D3D" stroke-width="3" stroke-linecap="round"/>
  <path d="M4 162V176C4 180.42 7.58 184 12 184H26" stroke="#0F2D3D" stroke-width="3" stroke-linecap="round"/>
  <path d="M162 184H176C180.42 184 184 180.42 184 176V162" stroke="#0F2D3D" stroke-width="3" stroke-linecap="round"/>
</svg>
''';

