import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../components/app_icon.dart';
import '../../components/primary_button.dart';
import '../../data/admin_data.dart';
import '../../data/app_state.dart';
import 'admin_header.dart';

/// Admin 02 · Admin-Only Visitor Forecasting (UC-18 Historical Data, UC-19 Linear Regression).
class AdminForecastScreen extends StatefulWidget {
  const AdminForecastScreen({super.key});

  @override
  State<AdminForecastScreen> createState() => _AdminForecastScreenState();
}

class _AdminForecastScreenState extends State<AdminForecastScreen> {
  int _selectedHorizon = 6;
  bool _useSeasonal = true;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppState.instance,
      builder: (context, _) {
        final state = AppState.instance;
        final visiblePoints =
            state.forecastSeries.take(_selectedHorizon).toList();
        int valueFor(ForecastPoint p) =>
            _useSeasonal ? p.predictedVisitors : p.baselineVisitors;
        final maxVal =
            visiblePoints.map(valueFor).reduce((a, b) => a > b ? a : b);
        final projectedVisitors =
            visiblePoints.fold<int>(0, (sum, p) => sum + valueFor(p));
        final projectedBillions =
            (projectedVisitors * state.avgRevenuePerVisitorIdr) / 1e9;

        return Scaffold(
          backgroundColor: AppColors.alabaster,
          body: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const AdminHeader(
                  title: 'Visitor Forecasting',
                  subtitle:
                      'Linear Regression baseline · Klungkung 2025–2026 data',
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
                                        'Source: ${ds.uploadedAt}',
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

                        // Step 2: Run Linear Regression Controls (UC-19)
                        AdminCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Run Linear Regression (UC-19)',
                                style: AppText.display(15),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'OLS Trend: y = 37,768 + 7,294t (fitted on 24 official Klungkung months).',
                                style: AppText.body(12,
                                    color: AppColors.textMuted),
                              ),
                              const SizedBox(height: Sp.md),
                              // Horizon selector
                              Row(
                                children: [
                                  for (final m in [3, 6, 12]) ...[
                                    Expanded(
                                      child: GestureDetector(
                                        onTap: () => setState(
                                            () => _selectedHorizon = m),
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                              vertical: 10),
                                          decoration: BoxDecoration(
                                            color: _selectedHorizon == m
                                                ? AppColors.marineSlate
                                                : AppColors.alabaster,
                                            borderRadius:
                                                BorderRadius.circular(10),
                                            border: Border.all(
                                              color: _selectedHorizon == m
                                                  ? AppColors.marineSlate
                                                  : AppColors.border,
                                            ),
                                          ),
                                          child: Text(
                                            '$m Months',
                                            textAlign: TextAlign.center,
                                            style: AppText.body(
                                              12,
                                              weight: FontWeight.w700,
                                              color: _selectedHorizon == m
                                                  ? AppColors.white
                                                  : AppColors.textSlate,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                    if (m != 12) const SizedBox(width: Sp.sm),
                                  ],
                                ],
                              ),
                              const SizedBox(height: Sp.sm),
                              // Seasonal index toggle
                              SwitchListTile.adaptive(
                                value: _useSeasonal,
                                onChanged: (v) {
                                  setState(() => _useSeasonal = v);
                                  state.runLinearForecast(_selectedHorizon,
                                      seasonal: v);
                                },
                                contentPadding: EdgeInsets.zero,
                                activeColor: AppColors.marineSlate,
                                title: Text(
                                  'Apply Monthly Seasonal Index',
                                  style: AppText.body(12.5,
                                      color: AppColors.textPrimary,
                                      weight: FontWeight.w600),
                                ),
                                subtitle: Text(
                                  'Adjusts straight OLS trend for High/Low season months',
                                  style: AppText.body(11,
                                      color: AppColors.textMuted),
                                ),
                              ),
                              const SizedBox(height: Sp.xs),
                              PrimaryButton(
                                text: 'Run Visitor Forecast',
                                onPressed: () {
                                  state.runLinearForecast(
                                    _selectedHorizon,
                                    seasonal: _useSeasonal,
                                  );
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      backgroundColor: AppColors.marineSlate,
                                      content: Text(
                                        '${_useSeasonal ? "Seasonal" : "Simple"} Linear Regression updated for next $_selectedHorizon months (2027).',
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

                        // Projected Totals Summary
                        Row(
                          children: [
                            Expanded(
                              child: _MetricChip(
                                label: 'EST. VISITORS (${_selectedHorizon}M)',
                                value:
                                    '${(projectedVisitors / 1e6).toStringAsFixed(2)}M',
                              ),
                            ),
                            const SizedBox(width: Sp.sm),
                            Expanded(
                              child: _MetricChip(
                                label: 'EST. REVENUE (${_selectedHorizon}M)',
                                value: 'Rp ${projectedBillions.toStringAsFixed(1)}B',
                                highlight: true,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: Sp.sm),

                        // Model Accuracy Metrics
                        Row(
                          children: [
                            Expanded(
                              child: _MetricChip(
                                label: 'MAE',
                                value: state.forecastMae.toStringAsFixed(0),
                              ),
                            ),
                            const SizedBox(width: Sp.sm),
                            Expanded(
                              child: _MetricChip(
                                label: 'RMSE',
                                value: state.forecastRmse.toStringAsFixed(0),
                              ),
                            ),
                            const SizedBox(width: Sp.sm),
                            Expanded(
                              child: _MetricChip(
                                label: 'MAPE',
                                value: '${state.forecastMape}%',
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: Sp.lg),

                        // Mobile-friendly Bar Chart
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
                                      '2027 Projected Arrivals ($_selectedHorizon mo)',
                                      style: AppText.display(15),
                                    ),
                                  ),
                                  const AdminBadge(
                                    label: 'OLS BASELINE',
                                    textColor: AppColors.coastalAccent,
                                    bgColor: AppColors.softCoastalTint,
                                  ),
                                ],
                              ),
                              const SizedBox(height: Sp.md),
                              for (final p in visiblePoints) ...[
                                _ForecastBarRow(
                                  month: p.month,
                                  visitors: valueFor(p),
                                  season: p.season,
                                  maxVal: maxVal,
                                ),
                                const SizedBox(height: 10),
                              ],
                              const Divider(height: 16),
                              Text(
                                'Baseline Linear Regression on official 2025–2026 Klungkung data (~Rp 25,380/visitor avg). High MAPE reflects the Sep–Dec 2026 policy surge; SARIMA benchmarking planned for BIT305.',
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
              ],
            ),
          ),
        );
      },
    );
  }

  void _showUploadSheet(BuildContext context) {
    final nameCtrl =
        TextEditingController(text: 'klungkung_nusa_penida_2025_2026.csv');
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
              'Import monthly visitor & earnings CSV from Dinas Pariwisata Klungkung.',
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
                    ? 'klungkung_update.csv'
                    : nameCtrl.text.trim();
                AppState.instance.uploadHistoricalDataset(
                  file,
                  24,
                  'Jan 2025 – Dec 2026',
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
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppText.body(10,
                color: AppColors.textMuted, weight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: AppText.display(
                16,
                color: highlight ? AppColors.valid : AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ForecastBarRow extends StatelessWidget {
  const _ForecastBarRow({
    required this.month,
    required this.visitors,
    required this.season,
    required this.maxVal,
  });

  final String month;
  final int visitors;
  final SeasonLevel season;
  final int maxVal;

  @override
  Widget build(BuildContext context) {
    final ratio = (visitors / maxVal).clamp(0.1, 1.0);
    final barColor = switch (season) {
      SeasonLevel.high => AppColors.marineSlate,
      SeasonLevel.mid => AppColors.coastalAccent,
      SeasonLevel.low => AppColors.heroAccent,
    };
    final seasonLabel = switch (season) {
      SeasonLevel.high => 'High',
      SeasonLevel.mid => 'Mid',
      SeasonLevel.low => 'Low',
    };

    return Row(
      children: [
        SizedBox(
          width: 34,
          child: Text(
            month,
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
          width: 84,
          child: Text(
            '${(visitors / 1000).toStringAsFixed(1)}k · $seasonLabel',
            textAlign: TextAlign.right,
            style: AppText.body(11,
                color: AppColors.textSlate, weight: FontWeight.w600),
          ),
        ),
      ],
    );
  }
}
