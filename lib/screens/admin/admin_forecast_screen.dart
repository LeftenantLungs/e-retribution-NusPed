import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../components/app_icon.dart';
import '../../components/primary_button.dart';
import '../../data/admin_data.dart';
import '../../data/app_state.dart';
import 'admin_header.dart';

/// Admin 02 · Admin-Only Visitor Forecasting (UC-18 Upload Data, UC-19 Run SARIMA).
class AdminForecastScreen extends StatefulWidget {
  const AdminForecastScreen({super.key});

  @override
  State<AdminForecastScreen> createState() => _AdminForecastScreenState();
}

class _AdminForecastScreenState extends State<AdminForecastScreen> {
  int _selectedHorizon = 6;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppState.instance,
      builder: (context, _) {
        final state = AppState.instance;
        final visiblePoints =
            state.forecastSeries.take(_selectedHorizon).toList();
        final maxVal = visiblePoints
            .map((p) => p.predictedVisitors)
            .reduce((a, b) => a > b ? a : b);

        return Scaffold(
          backgroundColor: AppColors.alabaster,
          body: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const AdminHeader(
                  title: 'Visitor Forecasting',
                  subtitle: 'Admin-only SARIMA prediction & seasonal planning',
                  trailing: AdminBadge(
                    label: 'ADMIN ONLY',
                    textColor: AppColors.heroTint,
                    bgColor: AppColors.harborCard,
                    borderColor: AppColors.harborBorder,
                  ),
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
                        // Step 1: Historical Dataset Upload (UC-18)
                        AdminCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      'Historical Data (UC-18)',
                                      style: AppText.display(15),
                                    ),
                                  ),
                                  TextButton.icon(
                                    onPressed: () => _showUploadSheet(context),
                                    icon: const AppSvgIcon('download',
                                        size: 15,
                                        color: AppColors.coastalAccent),
                                    label: Text(
                                      'Upload CSV',
                                      style: AppText.body(12,
                                          color: AppColors.coastalAccent,
                                          weight: FontWeight.w700),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: Sp.xs),
                              for (final ds in state.uploadedDatasets) ...[
                                Container(
                                  margin: const EdgeInsets.only(top: Sp.xs),
                                  padding: const EdgeInsets.all(Sp.md),
                                  decoration: BoxDecoration(
                                    color: AppColors.alabaster,
                                    borderRadius: BorderRadius.circular(12),
                                    border:
                                        Border.all(color: AppColors.border),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        ds.fileName,
                                        style: AppText.display(13),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        '${ds.rowCount} monthly rows · ${ds.dateRange}',
                                        style: AppText.body(11.5,
                                            color: AppColors.textMuted),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        'Uploaded: ${ds.uploadedAt}',
                                        style: AppText.body(11,
                                            color: AppColors.textSubtle),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(height: Sp.lg),

                        // Step 2: UC-19 hidden behind Under Construction overlay for FYP1
                        Stack(
                          children: [
                            IgnorePointer(
                              child: Opacity(
                                opacity: 0.16,
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    // Step 2: Run Forecast Controls (UC-19)
                                    AdminCard(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'Run SARIMA Prediction (UC-19)',
                                            style: AppText.display(15),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            'Select forecast horizon (COVID-19 structural break adjusted).',
                                            style: AppText.body(12,
                                                color: AppColors.textMuted),
                                          ),
                                          const SizedBox(height: Sp.md),
                                          Row(
                                            children: [
                                              for (final m in [3, 6, 12]) ...[
                                                Expanded(
                                                  child: GestureDetector(
                                                    onTap: () => setState(() =>
                                                        _selectedHorizon = m),
                                                    child: Container(
                                                      padding: const EdgeInsets
                                                          .symmetric(
                                                          vertical: 10),
                                                      decoration: BoxDecoration(
                                                        color: _selectedHorizon ==
                                                                m
                                                            ? AppColors
                                                                .marineSlate
                                                            : AppColors
                                                                .alabaster,
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(10),
                                                        border: Border.all(
                                                          color: _selectedHorizon ==
                                                                  m
                                                              ? AppColors
                                                                  .marineSlate
                                                              : AppColors
                                                                  .border,
                                                        ),
                                                      ),
                                                      child: Text(
                                                        '$m Months',
                                                        textAlign:
                                                            TextAlign.center,
                                                        style: AppText.body(
                                                          12,
                                                          weight:
                                                              FontWeight.w700,
                                                          color: _selectedHorizon ==
                                                                  m
                                                              ? AppColors.white
                                                              : AppColors
                                                                  .textSlate,
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                                if (m != 12)
                                                  const SizedBox(width: Sp.sm),
                                              ],
                                            ],
                                          ),
                                          const SizedBox(height: Sp.md),
                                          PrimaryButton(
                                            text: 'Run Visitor Forecast',
                                            onPressed: () {
                                              state.runSarimaForecast(
                                                  _selectedHorizon);
                                              ScaffoldMessenger.of(context)
                                                  .showSnackBar(
                                                SnackBar(
                                                  backgroundColor:
                                                      AppColors.marineSlate,
                                                  content: Text(
                                                    'SARIMA forecast updated for next $_selectedHorizon months.',
                                                    style: AppText.body(12.5,
                                                        color: AppColors.white),
                                                  ),
                                                ),
                                              );
                                            },
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(height: Sp.lg),

                                    // Model Accuracy Metrics
                                    Row(
                                      children: [
                                        Expanded(
                                          child: _MetricChip(
                                            label: 'MAE',
                                            value: state.forecastMae
                                                .toStringAsFixed(0),
                                          ),
                                        ),
                                        const SizedBox(width: Sp.sm),
                                        Expanded(
                                          child: _MetricChip(
                                            label: 'RMSE',
                                            value: state.forecastRmse
                                                .toStringAsFixed(0),
                                          ),
                                        ),
                                        const SizedBox(width: Sp.sm),
                                        Expanded(
                                          child: _MetricChip(
                                            label: 'MAPE',
                                            value: '${state.forecastMape}%',
                                            highlight: true,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: Sp.lg),

                                    // Mobile-friendly Bar Chart
                                    AdminCard(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            children: [
                                              Text(
                                                'Predicted Arrivals ($_selectedHorizon mo)',
                                                style: AppText.display(15),
                                              ),
                                              const AdminBadge(
                                                label: 'ESTIMATE',
                                                textColor:
                                                    AppColors.coastalAccent,
                                                bgColor:
                                                    AppColors.softCoastalTint,
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: Sp.md),
                                          for (final p in visiblePoints) ...[
                                            _ForecastBarRow(
                                                point: p, maxVal: maxVal),
                                            const SizedBox(height: 10),
                                          ],
                                          const Divider(height: 16),
                                          Text(
                                            'All forecast figures are statistical estimates (SARIMA vs. seasonal naive baseline; target MAPE < 15%).',
                                            style: AppText.body(11,
                                                color: AppColors.textMuted),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            Positioned.fill(
                              child: Center(
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: Sp.md),
                                  child: AdminCard(
                                    padding: const EdgeInsets.all(Sp.xl),
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.all(14),
                                          decoration: const BoxDecoration(
                                            color: AppColors.warningBg,
                                            shape: BoxShape.circle,
                                          ),
                                          child: const Icon(
                                            Icons.construction_rounded,
                                            size: 32,
                                            color: AppColors.warning,
                                          ),
                                        ),
                                        const SizedBox(height: Sp.md),
                                        const AdminBadge(
                                          label: 'UC-19 · FYP2 (BIT305)',
                                          textColor: AppColors.warning,
                                          bgColor: AppColors.warningBg,
                                        ),
                                        const SizedBox(height: Sp.sm),
                                        Text(
                                          'Under Construction',
                                          style: AppText.display(18),
                                          textAlign: TextAlign.center,
                                        ),
                                        const SizedBox(height: 6),
                                        Text(
                                          'SARIMA visitor forecasting will be enabled in FYP2. Historical CSV upload (UC-18) above remains active.',
                                          style: AppText.body(12.5,
                                              color: AppColors.textMuted),
                                          textAlign: TextAlign.center,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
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

  void _showUploadSheet(BuildContext context) {
    final nameCtrl =
        TextEditingController(text: 'klungkung_port_arrivals_q4_2026.csv');
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius:
            BorderRadius.vertical(top: Radius.circular(AppTheme.radiusSheet)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(
          Sp.xl,
          Sp.xl,
          Sp.xl,
          MediaQuery.viewInsetsOf(ctx).bottom + Sp.xl,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Upload Historical Dataset', style: AppText.display(17)),
            const SizedBox(height: 4),
            Text(
              'Import monthly visitor CSV from Dinas Pariwisata or BPS statistics.',
              style: AppText.body(12.5, color: AppColors.textMuted),
            ),
            const SizedBox(height: Sp.lg),
            TextField(
              controller: nameCtrl,
              decoration: const InputDecoration(labelText: 'CSV Filename'),
            ),
            const SizedBox(height: Sp.lg),
            PrimaryButton(
              text: 'Confirm Dataset Upload',
              onPressed: () {
                final file = nameCtrl.text.trim().isEmpty
                    ? 'nusa_penida_update.csv'
                    : nameCtrl.text.trim();
                AppState.instance.uploadHistoricalDataset(
                  file,
                  96,
                  'Jan 2019 – Dec 2026',
                );
                Navigator.of(ctx).pop();
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _MetricChip extends StatelessWidget {
  const _MetricChip({
    required this.label,
    required this.value,
    this.highlight = false,
  });

  final String label;
  final String value;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return AdminCard(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
      child: Column(
        children: [
          Text(
            label,
            style: AppText.body(10.5,
                color: AppColors.textMuted, weight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: AppText.display(
              16,
              color: highlight ? AppColors.valid : AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

class _ForecastBarRow extends StatelessWidget {
  const _ForecastBarRow({required this.point, required this.maxVal});

  final ForecastPoint point;
  final int maxVal;

  @override
  Widget build(BuildContext context) {
    final ratio = (point.predictedVisitors / maxVal).clamp(0.1, 1.0);
    final barColor = switch (point.season) {
      SeasonLevel.high => AppColors.marineSlate,
      SeasonLevel.mid => AppColors.coastalAccent,
      SeasonLevel.low => AppColors.heroAccent,
    };
    final seasonLabel = switch (point.season) {
      SeasonLevel.high => 'High',
      SeasonLevel.mid => 'Mid',
      SeasonLevel.low => 'Low',
    };

    return Row(
      children: [
        SizedBox(
          width: 34,
          child: Text(
            point.month,
            style: AppText.body(12,
                color: AppColors.textPrimary, weight: FontWeight.w700),
          ),
        ),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: Stack(
              children: [
                Container(height: 16, color: AppColors.mistNeutral),
                FractionallySizedBox(
                  widthFactor: ratio,
                  child: Container(height: 16, color: barColor),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: Sp.sm),
        SizedBox(
          width: 78,
          child: Text(
            '${(point.predictedVisitors / 1000).toStringAsFixed(1)}k · $seasonLabel',
            textAlign: TextAlign.right,
            style: AppText.body(11,
                color: AppColors.textSlate, weight: FontWeight.w600),
          ),
        ),
      ],
    );
  }
}
