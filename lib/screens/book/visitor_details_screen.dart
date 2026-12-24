import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme.dart';
import '../../components/app_icon.dart';
import '../../components/app_text_field.dart';
import '../../components/pass_summary_card.dart';
import '../../components/primary_button.dart';
import '../../data/app_state.dart';

/// Screen 07 · Visitor Details (UC-07 — Step 2 of 3).
class VisitorDetailsScreen extends StatefulWidget {
  const VisitorDetailsScreen({super.key});

  @override
  State<VisitorDetailsScreen> createState() => _VisitorDetailsScreenState();
}

class _VisitorDetailsScreenState extends State<VisitorDetailsScreen> {
  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  late final TextEditingController _countryController;
  late final TextEditingController _passportController;

  @override
  void initState() {
    super.initState();
    final b = AppState.instance.booking;
    _nameController = TextEditingController(text: b.leadName);
    _emailController = TextEditingController(text: b.email);
    _countryController = TextEditingController(text: b.nationality);
    _passportController = TextEditingController(text: b.idPassport);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _countryController.dispose();
    _passportController.dispose();
    super.dispose();
  }

  void _continue() {
    AppState.instance.updateBooking(() {
      final b = AppState.instance.booking;
      b.leadName = _nameController.text.trim();
      b.email = _emailController.text.trim();
      b.nationality = _countryController.text.trim();
      b.idPassport = _passportController.text.trim();
    });
    context.push('/book/checkout');
  }

  @override
  Widget build(BuildContext context) {
    final b = AppState.instance.booking;
    final additionalVisitors = <(String, String)>[];
    final extraAdults = (b.adults - 1).clamp(0, 10);
    for (var i = 0; i < extraAdults; i++) {
      final sampleName = i == 0 ? 'Jamie Morgan' : 'Guest Adult ${i + 2}';
      additionalVisitors.add((
        'Visitor ${additionalVisitors.length + 2} · $sampleName',
        'Adult · ${b.categoryLabel}',
      ));
    }
    for (var i = 0; i < b.children; i++) {
      final sampleName = i == 0 ? 'Riley Morgan' : 'Guest Child ${i + 1}';
      additionalVisitors.add((
        'Visitor ${additionalVisitors.length + 2} · $sampleName',
        'Child · ${b.categoryLabel}',
      ));
    }

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
      ),
      child: Scaffold(
        backgroundColor: AppColors.inkAbyss,
        body: Column(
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
                          'Visitor Details',
                          style: AppText.display(23, color: AppColors.white),
                        ),
                        Text(
                          'STEP 2 OF 3',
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
                  padding: const EdgeInsets.fromLTRB(Sp.xl, 20, Sp.xl, Sp.xl),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      PassSummaryCard(
                        imageAsset: 'assets/images/kelingking_beach.jpg',
                        dateLabel: AppState.formatWeekdayShort(b.visitDate),
                        subtitle:
                            '${b.categoryLabel}  ·  ${b.visitorBreakdown}',
                      ),
                      const SizedBox(height: 20),
                      Text(
                        'Lead Visitor',
                        style:
                            AppText.display(14, color: AppColors.textPrimary),
                      ),
                      const SizedBox(height: 12),
                      AppTextField(
                        label: 'Full Name',
                        svgIcon: 'profile',
                        controller: _nameController,
                        verified: _nameController.text.trim().isNotEmpty,
                        onChanged: (_) => setState(() {}),
                      ),
                      const SizedBox(height: 14),
                      AppTextField(
                        label: 'Ticket Delivery Email',
                        svgIcon: 'email',
                        keyboardType: TextInputType.emailAddress,
                        controller: _emailController,
                        verified: _emailController.text.contains('@'),
                        onChanged: (_) => setState(() {}),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: AppTextField(
                              label: 'Nationality',
                              svgIcon: 'language',
                              controller: _countryController,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: AppTextField(
                              label: 'ID / Passport No.',
                              svgIcon: 'passport_id',
                              controller: _passportController,
                              verified:
                                  _passportController.text.trim().length >= 5,
                              onChanged: (_) => setState(() {}),
                            ),
                          ),
                        ],
                      ),
                      if (additionalVisitors.isNotEmpty) ...[
                        const SizedBox(height: 20),
                        Text(
                          'Additional Visitors',
                          style: AppText.display(
                            14,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 10),
                        for (final item in additionalVisitors) ...[
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 10),
                            decoration: BoxDecoration(
                              color: AppColors.alabaster,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        item.$1,
                                        style: AppText.body(
                                          13,
                                          color: AppColors.textPrimary,
                                          weight: FontWeight.w600,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        item.$2,
                                        style: AppText.body(
                                          11,
                                          color: AppColors.textMuted,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const AppSvgIcon(
                                  'check',
                                  size: 16,
                                  color: AppColors.valid,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 10),
                        ],
                      ],
                      const SizedBox(height: 12),
                      Text(
                        'Your data is encrypted and used strictly for port entry verification.',
                        textAlign: TextAlign.center,
                        style: AppText.body(11, color: AppColors.textMuted),
                      ),
                      const SizedBox(height: 16),
                      PrimaryButton(
                        text: 'Continue to Checkout',
                        onPressed: _continue,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
