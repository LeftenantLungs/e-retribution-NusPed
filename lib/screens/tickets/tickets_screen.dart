import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../app/strings.dart';
import '../../app/theme.dart';
import '../../components/primary_button.dart';
import '../../components/section_card.dart';
import '../../data/tickets.dart';

class TicketsScreen extends StatefulWidget {
  const TicketsScreen({super.key});

  @override
  State<TicketsScreen> createState() => _TicketsScreenState();
}

class _TicketsScreenState extends State<TicketsScreen> {
  int _selectedTab = 0;
  final Set<String> _savedIds = {};

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(Sp.lg),
        children: [
          Text(
            S.ticketsTitle,
            style: t.headlineMedium?.copyWith(
              fontWeight: FontWeight.w800,
              color: AppColors.black,
            ),
          ),
          const SizedBox(height: Sp.xs),
          Text(
            S.ticketsSubtitle,
            style: t.bodyMedium?.copyWith(color: AppColors.midGrey),
          ),
          const SizedBox(height: Sp.lg),
          _TicketsTabBar(
            selectedIndex: _selectedTab,
            activeCount: activeTickets.length,
            onChanged: (i) => setState(() => _selectedTab = i),
          ),
          const SizedBox(height: Sp.lg),
          if (_selectedTab == 0) ...[
            if (activeTickets.isEmpty)
              _EmptyActiveState(onBookVisit: () => context.go('/home'))
            else
              for (final ticket in activeTickets) ...[
                _ActiveTicketCard(ticket: ticket),
                const SizedBox(height: Sp.md),
                _OfflineSaveButton(
                  saved: _savedIds.contains(ticket.id),
                  onPressed: () => setState(() {
                    if (_savedIds.contains(ticket.id)) {
                      _savedIds.remove(ticket.id);
                    } else {
                      _savedIds.add(ticket.id);
                    }
                  }),
                ),
                const SizedBox(height: Sp.lg),
              ],
          ] else ...[
            const Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  S.transactionHistory,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.2,
                    color: AppColors.midGrey,
                  ),
                ),
                Text(
                  '2026',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.midGrey,
                  ),
                ),
              ],
            ),
            const SizedBox(height: Sp.md),
            for (final ticket in pastTickets) ...[
              _PastTicketCard(
                ticket: ticket,
                onTap: () => _showTicketDetails(context, ticket),
              ),
              const SizedBox(height: Sp.md),
            ],
            const SizedBox(height: Sp.sm),
            _SupportCard(),
          ],
        ],
      ),
    );
  }

  void _showTicketDetails(BuildContext context, Ticket ticket) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius:
            BorderRadius.vertical(top: Radius.circular(AppTheme.radius)),
      ),
      builder: (_) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(Sp.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    S.ticketDetailsTitle,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: AppColors.black,
                    ),
                  ),
                  _StatusChip(status: ticket.status),
                ],
              ),
              const SizedBox(height: Sp.lg),
              _DetailRow(label: 'Ticket ID', value: ticket.id),
              _DetailRow(label: 'Visit date', value: ticket.visitDate),
              _DetailRow(label: 'Category', value: ticket.category),
              _DetailRow(label: 'Visitors', value: ticket.breakdownLabel),
              _DetailRow(label: 'Total', value: ticket.formattedAmount),
            ],
          ),
        ),
      ),
    );
  }
}

class _TicketsTabBar extends StatelessWidget {
  const _TicketsTabBar({
    required this.selectedIndex,
    required this.activeCount,
    required this.onChanged,
  });

  final int selectedIndex;
  final int activeCount;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final labels = [
      '${S.tabActivePrefix} ($activeCount)',
      S.tabPastTransactions,
    ];
    return Container(
      padding: const EdgeInsets.all(Sp.xs),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppTheme.radius),
        border: Border.all(color: AppColors.lightGrey),
      ),
      child: Row(
        children: [
          for (var i = 0; i < labels.length; i++)
            Expanded(
              child: GestureDetector(
                onTap: () => onChanged(i),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: Sp.md),
                  decoration: BoxDecoration(
                    color: selectedIndex == i
                        ? AppColors.darkGrey
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(Sp.md),
                  ),
                  child: Text(
                    labels[i],
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: selectedIndex == i
                          ? AppColors.white
                          : AppColors.midGrey,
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

class _ActiveTicketCard extends StatelessWidget {
  const _ActiveTicketCard({required this.ticket});

  final Ticket ticket;

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      S.passBannerLabel,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.2,
                        color: AppColors.midGrey,
                      ),
                    ),
                    SizedBox(height: Sp.xs),
                    Text(
                      S.passBannerTitle,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: AppColors.black,
                      ),
                    ),
                  ],
                ),
              ),
              _StatusChip(status: ticket.status),
            ],
          ),
          const SizedBox(height: Sp.lg),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    S.visitDateLabel,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.0,
                      color: AppColors.midGrey,
                    ),
                  ),
                  const SizedBox(height: Sp.xs),
                  Text(
                    ticket.visitDate,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppColors.black,
                    ),
                  ),
                ],
              ),
              Text(
                ticket.visitorsLabel,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.darkGrey,
                ),
              ),
            ],
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: Sp.lg),
            child: _DashedDivider(),
          ),
          Container(
            width: 164,
            height: 164,
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(AppTheme.radius),
              border: Border.all(color: AppColors.darkGrey, width: 2),
            ),
            child: const Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.qr_code_2, size: 88, color: AppColors.black),
                SizedBox(height: Sp.xs),
                Text(
                  S.qrCodeLabel,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.midGrey,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: Sp.lg),
          Text(
            ticket.id,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.6,
              color: AppColors.black,
            ),
          ),
          const SizedBox(height: Sp.xs),
          const Text(
            S.showOfficerCaption,
            style: TextStyle(fontSize: 12, color: AppColors.midGrey),
          ),
          const SizedBox(height: Sp.md),
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: Sp.md, vertical: Sp.xs + 2),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(Sp.xl),
              border: Border.all(color: AppColors.lightGrey),
            ),
            child: Text(
              '${ticket.holderName} · ${ticket.category} · ${ticket.breakdownLabel}',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: AppColors.darkGrey,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _OfflineSaveButton extends StatelessWidget {
  const _OfflineSaveButton({required this.saved, required this.onPressed});

  final bool saved;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        minimumSize: const Size.fromHeight(52),
        foregroundColor: AppColors.black,
        backgroundColor: AppColors.white,
        side: const BorderSide(color: AppColors.darkGrey),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTheme.radius),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (saved) ...[
            const Icon(Icons.check, size: 20),
            const SizedBox(width: Sp.sm),
          ],
          Text(
            saved ? S.savedOfflineButton : S.saveOfflineButton,
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

class _EmptyActiveState extends StatelessWidget {
  const _EmptyActiveState({required this.onBookVisit});

  final VoidCallback onBookVisit;

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      child: Column(
        children: [
          const Icon(Icons.confirmation_number_outlined,
              size: 48, color: AppColors.midGrey),
          const SizedBox(height: Sp.md),
          const Text(
            S.noActiveTickets,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.black,
            ),
          ),
          const SizedBox(height: Sp.lg),
          PrimaryButton(text: S.bookVisitButton, onPressed: onBookVisit),
        ],
      ),
    );
  }
}

class _PastTicketCard extends StatelessWidget {
  const _PastTicketCard({required this.ticket, required this.onTap});

  final Ticket ticket;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: SectionCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.confirmation_number_outlined,
                    size: 18, color: AppColors.darkGrey),
                const SizedBox(width: Sp.sm),
                Expanded(
                  child: Text(
                    ticket.visitDate,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppColors.black,
                    ),
                  ),
                ),
                _StatusChip(status: ticket.status),
              ],
            ),
            const SizedBox(height: Sp.xs),
            Text(
              ticket.id,
              style: const TextStyle(fontSize: 12, color: AppColors.midGrey),
            ),
            const SizedBox(height: Sp.md),
            Row(
              children: [
                Expanded(
                  child: Text(
                    '${ticket.visitorsLabel} · ${ticket.category}',
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.darkGrey,
                    ),
                  ),
                ),
                Text(
                  ticket.formattedAmount,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.black,
                  ),
                ),
                const SizedBox(width: Sp.xs),
                const Icon(Icons.chevron_right,
                    size: 18, color: AppColors.midGrey),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SupportCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            S.needPaymentHelp,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AppColors.black,
            ),
          ),
          const SizedBox(height: Sp.xs),
          TextButton(
            onPressed: () {},
            style: TextButton.styleFrom(
              padding: EdgeInsets.zero,
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: const Text(
              S.contactTourismSupport,
              style: TextStyle(
                color: AppColors.black,
                fontWeight: FontWeight.w600,
                decoration: TextDecoration.underline,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.status});

  final TicketStatus status;

  @override
  Widget build(BuildContext context) {
    final isValid = status == TicketStatus.valid;
    final isRefunded = status == TicketStatus.refunded;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: Sp.md, vertical: Sp.xs),
      decoration: BoxDecoration(
        color: isValid
            ? AppColors.darkGrey
            : isRefunded
                ? AppColors.white
                : AppColors.lightGrey,
        borderRadius: BorderRadius.circular(Sp.xl),
        border: isRefunded ? Border.all(color: AppColors.darkGrey) : null,
      ),
      child: Text(
        status.label.toUpperCase(),
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: isValid ? AppColors.white : AppColors.black,
        ),
      ),
    );
  }
}

class _DashedDivider extends StatelessWidget {
  const _DashedDivider();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (_, constraints) {
        const dashWidth = 6.0;
        const dashSpace = 4.0;
        final count = (constraints.maxWidth / (dashWidth + dashSpace)).floor();
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: List.generate(
            count,
            (_) => const SizedBox(
              width: dashWidth,
              height: 1,
              child: DecoratedBox(
                decoration: BoxDecoration(color: AppColors.lightGrey),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: Sp.md),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: AppColors.midGrey)),
          Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              color: AppColors.black,
            ),
          ),
        ],
      ),
    );
  }
}
