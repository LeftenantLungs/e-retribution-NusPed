import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../components/primary_button.dart';
import '../../data/app_state.dart';
import '../../data/places.dart';
import '../../data/tickets.dart';
import 'admin_header.dart';

/// Admin 03 · Configurable Retribution Rates (UC-20) & Destinations CRUD (UC-21).
class AdminManageScreen extends StatefulWidget {
  const AdminManageScreen({super.key});

  @override
  State<AdminManageScreen> createState() => _AdminManageScreenState();
}

class _AdminManageScreenState extends State<AdminManageScreen> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppState.instance,
      builder: (context, _) {
        final state = AppState.instance;
        return Scaffold(
          backgroundColor: AppColors.alabaster,
          body: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const AdminHeader(
                  title: 'Rates & Destinations',
                  subtitle: 'Live tariff rules (UC-20) & island spots (UC-21)',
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
                        _SegmentSwitch(
                          leftLabel: 'Retribution Rates',
                          rightLabel:
                              'Destinations (${state.managedDestinations.length})',
                          selected: _tab,
                          onChanged: (i) => setState(() => _tab = i),
                        ),
                        const SizedBox(height: Sp.lg),
                        if (_tab == 0)
                          _buildRatesTab(context, state)
                        else
                          _buildDestinationsTab(context, state),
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

  Widget _buildRatesTab(BuildContext context, AppState state) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AdminCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Active Tariff Schedule', style: AppText.display(15)),
                  const AdminBadge(
                    label: 'LIVE',
                    textColor: AppColors.valid,
                    bgColor: AppColors.validBg,
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                state.lastRateUpdated,
                style: AppText.body(12, color: AppColors.textMuted),
              ),
              const SizedBox(height: Sp.md),
              _RateRow(
                  label: 'Domestic · Adult',
                  amount: RetributionRates.domesticAdult),
              _RateRow(
                  label: 'Domestic · Child',
                  amount: RetributionRates.domesticChild),
              _RateRow(
                  label: 'Foreign · Adult',
                  amount: RetributionRates.foreignAdult),
              _RateRow(
                  label: 'Foreign · Child',
                  amount: RetributionRates.foreignChild),
              _RateRow(
                  label: 'Digital Service Fee',
                  amount: RetributionRates.serviceFee,
                  isLast: true),
              const SizedBox(height: Sp.md),
              PrimaryButton(
                text: 'Edit Retribution Rates',
                onPressed: () => _showEditRatesSheet(context),
              ),
            ],
          ),
        ),
        const SizedBox(height: Sp.md),
        AdminCard(
          padding: const EdgeInsets.all(Sp.md),
          child: Text(
            'Changes made here update the Tourist booking & checkout calculator immediately without recompiling the app (UC-20).',
            style: AppText.body(12, color: AppColors.textSecondary),
          ),
        ),
      ],
    );
  }

  Widget _buildDestinationsTab(BuildContext context, AppState state) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PrimaryButton(
          text: '+ Add Tourist Destination',
          onPressed: () => _showAddDestinationSheet(context),
        ),
        const SizedBox(height: Sp.md),
        for (final p in state.managedDestinations) ...[
          AdminCard(
            padding: const EdgeInsets.all(Sp.md),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.asset(
                    p.imageAsset,
                    width: 64,
                    height: 64,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(width: Sp.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${p.region} · ${p.category.toUpperCase()}',
                        style: AppText.body(10,
                            color: AppColors.textMuted,
                            weight: FontWeight.w700),
                      ),
                      const SizedBox(height: 2),
                      Text(p.name, style: AppText.display(14.5)),
                      const SizedBox(height: 2),
                      Text(
                        p.bestTime,
                        style: AppText.body(11.5, color: AppColors.textMuted),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => state.removeDestination(p.id),
                  icon: const Icon(Icons.delete_outline,
                      size: 20, color: AppColors.invalid),
                ),
              ],
            ),
          ),
          const SizedBox(height: Sp.sm),
        ],
      ],
    );
  }

  void _showEditRatesSheet(BuildContext context) {
    final domAdult =
        TextEditingController(text: '${RetributionRates.domesticAdult}');
    final domChild =
        TextEditingController(text: '${RetributionRates.domesticChild}');
    final forAdult =
        TextEditingController(text: '${RetributionRates.foreignAdult}');
    final forChild =
        TextEditingController(text: '${RetributionRates.foreignChild}');
    final fee = TextEditingController(text: '${RetributionRates.serviceFee}');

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
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Edit Retribution Rates (IDR)', style: AppText.display(17)),
              const SizedBox(height: Sp.md),
              _numField(domAdult, 'Domestic Adult (Rp)'),
              const SizedBox(height: Sp.sm),
              _numField(domChild, 'Domestic Child (Rp)'),
              const SizedBox(height: Sp.sm),
              _numField(forAdult, 'Foreign Adult (Rp)'),
              const SizedBox(height: Sp.sm),
              _numField(forChild, 'Foreign Child (Rp)'),
              const SizedBox(height: Sp.sm),
              _numField(fee, 'Service Fee (Rp)'),
              const SizedBox(height: Sp.lg),
              PrimaryButton(
                text: 'Save & Publish Rates',
                onPressed: () {
                  AppState.instance.updateRetributionRates(
                    domesticAdult: int.tryParse(domAdult.text) ??
                        RetributionRates.domesticAdult,
                    domesticChild: int.tryParse(domChild.text) ??
                        RetributionRates.domesticChild,
                    foreignAdult: int.tryParse(forAdult.text) ??
                        RetributionRates.foreignAdult,
                    foreignChild: int.tryParse(forChild.text) ??
                        RetributionRates.foreignChild,
                    serviceFee:
                        int.tryParse(fee.text) ?? RetributionRates.serviceFee,
                  );
                  Navigator.of(ctx).pop();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showAddDestinationSheet(BuildContext context) {
    final nameCtrl = TextEditingController();
    final regionCtrl = TextEditingController(text: 'EAST COAST');
    final bestCtrl = TextEditingController(text: 'Best 07:00 – 10:00 AM');
    final tipCtrl =
        TextEditingController(text: 'Bring drinking water and sturdy shoes.');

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
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Add Destination (UC-21)', style: AppText.display(17)),
              const SizedBox(height: Sp.md),
              TextField(
                controller: nameCtrl,
                decoration:
                    const InputDecoration(labelText: 'Destination Name'),
              ),
              const SizedBox(height: Sp.sm),
              TextField(
                controller: regionCtrl,
                decoration: const InputDecoration(labelText: 'Region'),
              ),
              const SizedBox(height: Sp.sm),
              TextField(
                controller: bestCtrl,
                decoration: const InputDecoration(labelText: 'Best Visit Time'),
              ),
              const SizedBox(height: Sp.sm),
              TextField(
                controller: tipCtrl,
                decoration: const InputDecoration(labelText: 'Safety Tip'),
              ),
              const SizedBox(height: Sp.lg),
              PrimaryButton(
                text: 'Add Destination',
                onPressed: () {
                  if (nameCtrl.text.trim().isEmpty) return;
                  AppState.instance.addDestination(
                    DestinationPlace(
                      id: 'custom_${DateTime.now().millisecondsSinceEpoch}',
                      name: nameCtrl.text.trim(),
                      region: regionCtrl.text.trim().toUpperCase(),
                      locationDetail: '${regionCtrl.text.trim()} · Nusa Penida',
                      category: 'Nature',
                      bestTime: bestCtrl.text.trim(),
                      bestTimeDetail: bestCtrl.text.trim(),
                      trailTime: '~20 min',
                      accessType: 'Viewpoint',
                      shortMeta: bestCtrl.text.trim(),
                      safetyTip: tipCtrl.text.trim(),
                      description:
                          'Official destination added via the Dinas Pariwisata Klungkung Admin Portal.',
                      imageAsset: 'assets/images/diamond_beach.jpg',
                      homeCtaLabel: 'Explore Details · Included',
                    ),
                  );
                  Navigator.of(ctx).pop();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _numField(TextEditingController ctrl, String label) {
    return TextField(
      controller: ctrl,
      keyboardType: TextInputType.number,
      decoration: InputDecoration(labelText: label),
    );
  }
}

class _RateRow extends StatelessWidget {
  const _RateRow({
    required this.label,
    required this.amount,
    this.isLast = false,
  });

  final String label;
  final int amount;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        border: isLast
            ? null
            : const Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: AppText.body(13.5, color: AppColors.textSlate)),
          Text(formatIdr(amount), style: AppText.display(14)),
        ],
      ),
    );
  }
}

class _SegmentSwitch extends StatelessWidget {
  const _SegmentSwitch({
    required this.leftLabel,
    required this.rightLabel,
    required this.selected,
    required this.onChanged,
  });

  final String leftLabel;
  final String rightLabel;
  final int selected;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          for (var i = 0; i < 2; i++)
            Expanded(
              child: GestureDetector(
                onTap: () => onChanged(i),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  decoration: BoxDecoration(
                    color: selected == i
                        ? AppColors.marineSlate
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    i == 0 ? leftLabel : rightLabel,
                    textAlign: TextAlign.center,
                    style: AppText.body(
                      12.5,
                      weight: FontWeight.w700,
                      color:
                          selected == i ? AppColors.white : AppColors.textMuted,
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
