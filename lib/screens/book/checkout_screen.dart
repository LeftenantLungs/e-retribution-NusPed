import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme.dart';
import '../../components/app_icon.dart';
import '../../components/pass_summary_card.dart';
import '../../components/primary_button.dart';
import '../../data/app_state.dart';
import '../../data/tickets.dart';
import '../../services/payment_service.dart';

/// Screen 08 · Checkout & Payment (UC-13 — Step 3 of 3, Midtrans Snap Integration).
class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  static const _methods = [
    ('QRIS (Instant)', 'Scan with any banking or e-wallet app'),
    ('Virtual Account', 'BCA, BNI, BRI, Mandiri via Midtrans'),
    ('Credit / Debit Card', 'Visa, Mastercard · 3D Secure'),
    ('E-Wallet', 'GoPay, OVO, DANA, ShopeePay'),
  ];

  bool _creatingPayment = false;

  Future<void> _startMidtransPayment() async {
    if (_creatingPayment) return;
    setState(() => _creatingPayment = true);
    final state = AppState.instance;
    try {
      final session =
          await PaymentService.instance.createMidtransTransaction(state.booking);
      if (!mounted) return;
      context.push('/book/pay', extra: session);
    } on PaymentApiException catch (e) {
      if (!mounted) return;
      await _showPaymentErrorSheet(e);
    } finally {
      if (mounted) setState(() => _creatingPayment = false);
    }
  }

  Future<void> _showPaymentErrorSheet(PaymentApiException err) async {
    final choice = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: const EdgeInsets.fromLTRB(Sp.xl, 16, Sp.xl, Sp.xl),
        decoration: const BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppTheme.radiusSheet),
          ),
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                err.isNetworkError
                    ? 'Payment Server Offline'
                    : 'Midtrans Checkout Error',
                style: AppText.display(18, color: AppColors.textPrimary),
              ),
              const SizedBox(height: 8),
              Text(
                err.isNetworkError
                    ? '${err.message}\n\nStart the FastAPI backend first:\nuvicorn app.main:app --host 0.0.0.0 --port 8000'
                    : err.message,
                style: AppText.body(
                  12.5,
                  color: AppColors.textSecondary,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 18),
              PrimaryButton(
                text: 'Retry Midtrans Checkout',
                height: 46,
                showChevron: false,
                onPressed: () => Navigator.pop(ctx, 'retry'),
              ),
              const SizedBox(height: 10),
              SecondaryPillButton(
                text: 'Continue Offline Demo',
                height: 46,
                onPressed: () => Navigator.pop(ctx, 'offline'),
              ),
            ],
          ),
        ),
      ),
    );

    if (!mounted) return;
    if (choice == 'retry') {
      _startMidtransPayment();
    } else if (choice == 'offline') {
      AppState.instance.confirmPayment();
      context.go('/book/confirmed');
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = AppState.instance;
    final b = state.booking;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
      ),
      child: Scaffold(
        backgroundColor: AppColors.inkAbyss,
        body: ListenableBuilder(
          listenable: state,
          builder: (context, _) {
            final adultRate = RetributionRates.adultPrice(b.category);
            final childRate = RetributionRates.childPrice(b.category);

            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SafeArea(
                  bottom: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(Sp.xl, 10, Sp.xl, 18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Stack(
                          alignment: Alignment.center,
                          children: [
                            Align(
                              alignment: Alignment.centerLeft,
                              child: GestureDetector(
                                onTap: () => context.pop(),
                                behavior: HitTestBehavior.opaque,
                                child: const Padding(
                                  padding: EdgeInsets.all(4),
                                  child: AppSvgIcon(
                                    'arrow_back',
                                    size: 20,
                                    color: AppColors.heroText,
                                  ),
                                ),
                              ),
                            ),
                            const BrandCenterWordmark(),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Checkout',
                              style:
                                  AppText.display(24, color: AppColors.white),
                            ),
                            Text(
                              'STEP 3 OF 3',
                              style: AppText.body(
                                11,
                                color: AppColors.heroAccent,
                                weight: FontWeight.w600,
                              ),
                            ),
                          ],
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
                    child: SingleChildScrollView(
                      padding:
                          const EdgeInsets.fromLTRB(Sp.xl, 20, Sp.xl, Sp.xl),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          PassSummaryCard(
                            imageAsset: 'assets/images/diamond_beach.jpg',
                            dateLabel:
                                AppState.formatWeekdayShort(b.visitDate),
                            subtitle:
                                '${b.categoryLabel}  ·  ${b.visitorBreakdown}',
                          ),
                          const SizedBox(height: 20),

                          // Your Order Breakdown
                          Text(
                            'Your Order',
                            style: AppText.display(
                              15,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 12),
                          if (b.adults > 0) ...[
                            _OrderLine(
                              label:
                                  '${b.adults} ${b.categoryLabel} Adult${b.adults > 1 ? 's' : ''} × ${formatIdr(adultRate)}',
                              amount: formatIdr(b.adultSubtotal),
                            ),
                            const SizedBox(height: 8),
                          ],
                          if (b.children > 0) ...[
                            _OrderLine(
                              label:
                                  '${b.children} ${b.categoryLabel} Child${b.children > 1 ? 'ren' : ''} × ${formatIdr(childRate)}',
                              amount: formatIdr(b.childSubtotal),
                            ),
                            const SizedBox(height: 8),
                          ],
                          _OrderLine(
                            label: 'Service Fee (Payment Gateway)',
                            amount: formatIdr(RetributionRates.serviceFee),
                          ),
                          const SizedBox(height: 14),

                          // Highlighted Neutral Soft Coastal Total Bar
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 12),
                            decoration: BoxDecoration(
                              color: AppColors.softCoastalTint,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Total',
                                  style: AppText.display(
                                    14,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                Text(
                                  formatIdr(b.grandTotal),
                                  style: AppText.display(
                                    16,
                                    color: AppColors.marineSlate,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 22),
                          Text(
                            'Payment Method',
                            style: AppText.display(
                              15,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 12),

                          for (final method in _methods) ...[
                            _PaymentMethodTile(
                              title: method.$1,
                              subtitle: method.$2,
                              selected: b.paymentMethod == method.$1,
                              onTap: () => state.updateBooking(
                                () => b.paymentMethod = method.$1,
                              ),
                            ),
                            const SizedBox(height: 10),
                          ],

                          const SizedBox(height: 12),
                          PrimaryButton(
                            text: _creatingPayment
                                ? 'Connecting to Midtrans...'
                                : 'Pay ${formatIdr(b.grandTotal)}',
                            leadingSvgIcon: 'lock_pay',
                            onPressed:
                                _creatingPayment ? null : _startMidtransPayment,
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

class _OrderLine extends StatelessWidget {
  const _OrderLine({required this.label, required this.amount});

  final String label;
  final String amount;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            label,
            style: AppText.body(12, color: AppColors.textSecondary),
          ),
        ),
        Text(
          amount,
          style: AppText.body(
            12,
            color: AppColors.textPrimary,
            weight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _PaymentMethodTile extends StatelessWidget {
  const _PaymentMethodTile({
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        decoration: BoxDecoration(
          color: selected ? AppColors.selectedCardBg : AppColors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? AppColors.marineSlate : AppColors.border,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 18,
              height: 18,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: selected ? AppColors.marineSlate : Colors.transparent,
                border: Border.all(
                  color:
                      selected ? AppColors.marineSlate : AppColors.borderStrong,
                  width: 1.5,
                ),
              ),
              child: selected
                  ? Center(
                      child: Container(
                        width: 6,
                        height: 6,
                        decoration: const BoxDecoration(
                          color: AppColors.white,
                          shape: BoxShape.circle,
                        ),
                      ),
                    )
                  : null,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppText.display(13, color: AppColors.textPrimary),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: AppText.body(11, color: AppColors.textMuted),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
