import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../components/app_icon.dart';
import '../../components/primary_button.dart';
import '../../data/app_state.dart';
import '../../services/payment_service.dart';

/// Screen 09 · Payment Confirmed (UC-13) with back-to-Book arrow and live PDF receipt download.
class PaymentConfirmedScreen extends StatefulWidget {
  const PaymentConfirmedScreen({super.key});

  @override
  State<PaymentConfirmedScreen> createState() => _PaymentConfirmedScreenState();
}

class _PaymentConfirmedScreenState extends State<PaymentConfirmedScreen> {
  bool _downloadingPdf = false;

  Future<void> _downloadReceipt(String ticketCode) async {
    if (_downloadingPdf) return;
    setState(() => _downloadingPdf = true);
    try {
      final result =
          await PaymentService.instance.downloadReceiptPdf(ticketCode);
      if (!mounted) return;
      final kb = (result.byteLength / 1024).toStringAsFixed(1);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Receipt ${result.fileName} ($kb KB) saved to ${result.savedPath}',
          ),
          duration: const Duration(seconds: 4),
        ),
      );
    } on PaymentApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.message),
          backgroundColor: AppColors.invalid,
        ),
      );
    } finally {
      if (mounted) setState(() => _downloadingPdf = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = AppState.instance;
    final ticket = state.lastConfirmedTicket ?? state.tickets.first;

    final rows = [
      ('Visit Date', ticket.fullDateLabel, false, false),
      (
        'Lead Visitor',
        '${ticket.leadVisitor} (${ticket.nationality})',
        false,
        false
      ),
      (
        'Visitors',
        '${ticket.adults} ${ticket.categoryLabel} Adult${ticket.adults > 1 ? 's' : ''}${ticket.children > 0 ? ', ${ticket.children} ${ticket.categoryLabel} Child${ticket.children > 1 ? 'ren' : ''}' : ''}',
        false,
        false
      ),
      ('Payment Method', ticket.paymentMethod, false, false),
      ('Total Paid', formatIdr(ticket.totalPaid), true, false),
      ('Status', 'Confirmed · Paid', true, true),
    ];

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
      ),
      child: Scaffold(
        backgroundColor: AppColors.inkAbyss,
        body: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: IntrinsicHeight(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SafeArea(
                        bottom: false,
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(
                              Sp.xl, 10, Sp.xl, 26),
                          child: Column(
                            children: [
                              Stack(
                                alignment: Alignment.center,
                                children: [
                                  Align(
                                    alignment: Alignment.centerLeft,
                                    child: GestureDetector(
                                      onTap: () => context.go('/book'),
                                      behavior: HitTestBehavior.opaque,
                                      child: const Tooltip(
                                        message: 'Back to Book Pass',
                                        child: Padding(
                                          padding: EdgeInsets.all(4),
                                          child: AppSvgIcon(
                                            'arrow_back',
                                            size: 20,
                                            color: AppColors.heroText,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  const BrandCenterWordmark(),
                                ],
                              ),
                              const SizedBox(height: 18),
                              Container(
                                width: 64,
                                height: 64,
                                decoration: BoxDecoration(
                                  color: AppColors.valid,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: AppColors.validBorder,
                                    width: 2,
                                  ),
                                ),
                                alignment: Alignment.center,
                                child: const AppSvgIcon(
                                  'check',
                                  size: 30,
                                  color: AppColors.white,
                                ),
                              ),
                              const SizedBox(height: 14),
                              Text(
                                'Payment Confirmed',
                                textAlign: TextAlign.center,
                                style: AppText.display(
                                  24,
                                  color: AppColors.white,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'Your official Nusa Penida island pass is ready.',
                                textAlign: TextAlign.center,
                                style: AppText.body(
                                  13,
                                  color: AppColors.heroMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      Expanded(
                        child: Container(
                          decoration: const BoxDecoration(
                            color: AppColors.white,
                            borderRadius: BorderRadius.vertical(
                              top: Radius.circular(AppTheme.radiusSheet),
                            ),
                          ),
                          padding: const EdgeInsets.fromLTRB(
                              Sp.xl, 24, Sp.xl, Sp.xl),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    vertical: 16, horizontal: 16),
                                decoration: BoxDecoration(
                                  color: AppColors.softCoastalTint,
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: Column(
                                  children: [
                                    Text(
                                      'BOOKING REFERENCE',
                                      style: AppText.body(
                                        10,
                                        color: AppColors.textSecondary,
                                        weight: FontWeight.w600,
                                        letterSpacing: 1.0,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      ticket.id,
                                      style: AppText.display(
                                        22,
                                        color: AppColors.marineSlate,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 20),
                              for (var i = 0; i < rows.length; i++) ...[
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      rows[i].$1,
                                      style: AppText.body(
                                        12,
                                        color: AppColors.textMuted,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Flexible(
                                      child: Text(
                                        rows[i].$2,
                                        textAlign: TextAlign.right,
                                        style: AppText.body(
                                          13,
                                          color: rows[i].$4
                                              ? AppColors.valid
                                              : AppColors.textPrimary,
                                          weight: rows[i].$3
                                              ? FontWeight.w700
                                              : FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                if (i < rows.length - 1)
                                  const Padding(
                                    padding: EdgeInsets.symmetric(vertical: 11),
                                    child: Divider(
                                      height: 1,
                                      color: AppColors.mistNeutral,
                                    ),
                                  ),
                              ],
                              const SizedBox(height: 18),
                              Text(
                                'Digital receipt ready for ${state.booking.email}',
                                textAlign: TextAlign.center,
                                style: AppText.body(
                                  11,
                                  color: AppColors.textMuted,
                                ),
                              ),
                              const Spacer(),
                              const SizedBox(height: 20),
                              PrimaryButton(
                                text: 'View My Digital Ticket',
                                onPressed: () => context.go('/tickets'),
                              ),
                              const SizedBox(height: 12),
                              SafeArea(
                                top: false,
                                child: SecondaryPillButton(
                                  text: _downloadingPdf
                                      ? 'Downloading Receipt PDF...'
                                      : 'Download Receipt (PDF)',
                                  leadingSvgIcon: 'download',
                                  onPressed: _downloadingPdf
                                      ? null
                                      : () => _downloadReceipt(ticket.id),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
