import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme.dart';
import '../../components/app_icon.dart';
import '../../components/primary_button.dart';
import '../../data/app_state.dart';
import '../../data/tickets.dart';

/// Screen 06 · Book Pass — Date & Visitors (UC-06 — Navbar Book Tab, zero crowd forecast).
class BookPassScreen extends StatefulWidget {
  const BookPassScreen({super.key});

  @override
  State<BookPassScreen> createState() => _BookPassScreenState();
}

class _BookPassScreenState extends State<BookPassScreen> {
  static const _months = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];
  static const _dayHeaders = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

  late int _viewYear;
  late int _viewMonth;

  @override
  void initState() {
    super.initState();
    final d = AppState.instance.booking.visitDate;
    _viewYear = d.year;
    _viewMonth = d.month;
  }

  void _shiftMonth(int delta) {
    setState(() {
      final dt = DateTime(_viewYear, _viewMonth + delta, 1);
      _viewYear = dt.year;
      _viewMonth = dt.month;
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
            final b = state.booking;
            final daysInMonth = DateUtils.getDaysInMonth(_viewYear, _viewMonth);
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
                        const BrandCenterWordmark(),
                        const SizedBox(height: 14),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                'Book Island Pass',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppText.display(
                                  23,
                                  color: AppColors.white,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 5),
                              decoration: BoxDecoration(
                                color: AppColors.harborSlate,
                                borderRadius: BorderRadius.circular(12),
                                border:
                                    Border.all(color: AppColors.harborBorder),
                              ),
                              child: Text(
                                'STEP 1 / 3',
                                style: AppText.body(
                                  10,
                                  color: AppColors.heroTint,
                                  weight: FontWeight.w600,
                                ),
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
                          const EdgeInsets.fromLTRB(Sp.xl, 18, Sp.xl, Sp.xl),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Calendar Card (clean, zero crowd forecast dots)
                          Container(
                            padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
                            decoration: BoxDecoration(
                              color: AppColors.alabaster,
                              borderRadius:
                                  BorderRadius.circular(AppTheme.radiusCard),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: Column(
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        '${_months[_viewMonth - 1]} $_viewYear',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: AppText.display(
                                          14,
                                          color: AppColors.textPrimary,
                                        ),
                                      ),
                                    ),
                                    Row(
                                      children: [
                                        _MonthArrow(
                                          symbol: '‹',
                                          onTap: () => _shiftMonth(-1),
                                        ),
                                        const SizedBox(width: 12),
                                        _MonthArrow(
                                          symbol: '›',
                                          onTap: () => _shiftMonth(1),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                Row(
                                  children: [
                                    for (final d in _dayHeaders)
                                      Expanded(
                                        child: Text(
                                          d,
                                          textAlign: TextAlign.center,
                                          style: AppText.body(
                                            10,
                                            color: AppColors.textMuted,
                                            weight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                GridView.builder(
                                  shrinkWrap: true,
                                  physics: const NeverScrollableScrollPhysics(),
                                  gridDelegate:
                                      const SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: 7,
                                    mainAxisExtent: 34,
                                  ),
                                  itemCount: daysInMonth,
                                  itemBuilder: (context, index) {
                                    final day = index + 1;
                                    final date =
                                        DateTime(_viewYear, _viewMonth, day);
                                    final selected = b.visitDate.year ==
                                            date.year &&
                                        b.visitDate.month == date.month &&
                                        b.visitDate.day == date.day;
                                    final muted = _viewYear == 2026 &&
                                        _viewMonth == 11 &&
                                        day < 19;
                                    return GestureDetector(
                                      onTap: muted
                                          ? null
                                          : () => state.updateBooking(
                                              () => b.visitDate = date),
                                      child: Center(
                                        child: Container(
                                          width: 30,
                                          height: 30,
                                          alignment: Alignment.center,
                                          decoration: selected
                                              ? const BoxDecoration(
                                                  color: AppColors.marineSlate,
                                                  shape: BoxShape.circle,
                                                )
                                              : null,
                                          child: Text(
                                            '$day',
                                            style: AppText.body(
                                              12,
                                              weight: selected
                                                  ? FontWeight.w700
                                                  : FontWeight.w500,
                                              color: selected
                                                  ? AppColors.white
                                                  : muted
                                                      ? AppColors.textSubtle
                                                      : AppColors.textPrimary,
                                            ),
                                          ),
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 18),
                          Text(
                            'Visitor Category',
                            style: AppText.display(
                              14,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 10),

                          // Domestic / Foreign Segmented Toggle
                          Container(
                            height: 40,
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: AppColors.mistNeutral,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(
                              children: [
                                _SegmentTab(
                                  label: 'Domestic (WNI)',
                                  selected:
                                      b.category == VisitorCategory.domestic,
                                  onTap: () => state.updateBooking(
                                    () =>
                                        b.category = VisitorCategory.domestic,
                                  ),
                                ),
                                _SegmentTab(
                                  label: 'Foreign (WNA)',
                                  selected:
                                      b.category == VisitorCategory.foreign,
                                  onTap: () => state.updateBooking(
                                    () => b.category = VisitorCategory.foreign,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 14),

                          // Adult & Child Steppers
                          _VisitorStepperRow(
                            title: 'Adult (12+)',
                            priceLabel: '${formatIdr(adultRate)} / person',
                            count: b.adults,
                            onDecrement: b.adults > 1
                                ? () => state.updateBooking(() => b.adults -= 1)
                                : null,
                            onIncrement: () =>
                                state.updateBooking(() => b.adults += 1),
                          ),
                          const SizedBox(height: 10),
                          _VisitorStepperRow(
                            title: 'Child (2–11)',
                            priceLabel: '${formatIdr(childRate)} / person',
                            count: b.children,
                            onDecrement: b.children > 0
                                ? () =>
                                    state.updateBooking(() => b.children -= 1)
                                : null,
                            onIncrement: () =>
                                state.updateBooking(() => b.children += 1),
                          ),

                          const SizedBox(height: 14),

                          // Summary Strip (Soft Coastal Tint)
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 13),
                            decoration: BoxDecoration(
                              color: AppColors.softCoastalTint,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    '${AppState.formatWeekdayShort(b.visitDate)}  ·  ${b.totalVisitors} Visitor${b.totalVisitors > 1 ? 's' : ''}',
                                    style: AppText.body(
                                      12,
                                      color: AppColors.textSlate,
                                      weight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                                Text(
                                  formatIdr(b.subtotal),
                                  style: AppText.display(
                                    16,
                                    color: AppColors.marineSlate,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 14),
                          PrimaryButton(
                            text: 'Continue to Visitor Details',
                            onPressed: () => context.push('/book/details'),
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

class _MonthArrow extends StatelessWidget {
  const _MonthArrow({required this.symbol, required this.onTap});

  final String symbol;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        child: Text(
          symbol,
          style: AppText.body(
            18,
            color: AppColors.textSecondary,
            weight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

class _SegmentTab extends StatelessWidget {
  const _SegmentTab({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          decoration: BoxDecoration(
            color: selected ? AppColors.marineSlate : Colors.transparent,
            borderRadius: BorderRadius.circular(16),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: AppText.body(
              12,
              color: selected ? AppColors.white : AppColors.textSecondary,
              weight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}

class _VisitorStepperRow extends StatelessWidget {
  const _VisitorStepperRow({
    required this.title,
    required this.priceLabel,
    required this.count,
    required this.onDecrement,
    required this.onIncrement,
  });

  final String title;
  final String priceLabel;
  final int count;
  final VoidCallback? onDecrement;
  final VoidCallback onIncrement;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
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
                  title,
                  style: AppText.display(14, color: AppColors.textPrimary),
                ),
                const SizedBox(height: 2),
                Text(
                  priceLabel,
                  style: AppText.body(12, color: AppColors.textMuted),
                ),
              ],
            ),
          ),
          GestureDetector(
            onTap: onDecrement,
            child: Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                color: AppColors.mistNeutral
                    .withValues(alpha: onDecrement == null ? 0.5 : 1),
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Text(
                '−',
                style: AppText.body(
                  16,
                  color: onDecrement == null
                      ? AppColors.textSubtle
                      : AppColors.textPrimary,
                  weight: FontWeight.w600,
                ),
              ),
            ),
          ),
          SizedBox(
            width: 34,
            child: Text(
              '$count',
              textAlign: TextAlign.center,
              style: AppText.display(14, color: AppColors.textPrimary),
            ),
          ),
          GestureDetector(
            onTap: onIncrement,
            child: Container(
              width: 30,
              height: 30,
              decoration: const BoxDecoration(
                color: AppColors.marineSlate,
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Text(
                '+',
                style: AppText.body(
                  16,
                  color: AppColors.white,
                  weight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
