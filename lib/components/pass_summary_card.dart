import 'package:material_ui/material_ui.dart';

import '../app/theme.dart';

/// Compact pass summary card used in Screens 07 (Visitor Details) & 08 (Checkout).
class PassSummaryCard extends StatelessWidget {
  const PassSummaryCard({
    super.key,
    required this.imageAsset,
    required this.dateLabel,
    required this.subtitle,
  });

  final String imageAsset;
  final String dateLabel;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.alabaster,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(11),
            child: Image.asset(
              imageAsset,
              width: 56,
              height: 56,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Nusa Penida Island Pass',
                  style: AppText.display(14, color: AppColors.textPrimary),
                ),
                const SizedBox(height: 2),
                Text(
                  '$dateLabel  ·  Official Entry',
                  style: AppText.body(
                    11,
                    color: AppColors.textSecondary,
                    weight: FontWeight.w500,
                  ),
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
    );
  }
}
