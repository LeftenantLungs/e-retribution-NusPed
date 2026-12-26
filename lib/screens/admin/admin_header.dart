import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme.dart';
import '../../components/app_icon.dart';

/// Compact dark coastal header shared by all 5 Admin Portal screens.
class AdminHeader extends StatelessWidget {
  const AdminHeader({
    super.key,
    required this.title,
    required this.subtitle,
    this.trailing,
  });

  final String title;
  final String subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.inkAbyss,
      padding: const EdgeInsets.fromLTRB(Sp.lg, Sp.md, Sp.lg, Sp.xl + 8),
      child: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const BrandMarkRow(onDark: true, subtitle: 'ADMIN PORTAL'),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (trailing != null) ...[
                      trailing!,
                      const SizedBox(width: Sp.sm),
                    ],
                    InkWell(
                      onTap: () => _confirmLogout(context),
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColors.harborCard,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.harborBorder),
                        ),
                        child: const AppSvgIcon(
                          'log_out',
                          size: 18,
                          color: AppColors.heroText,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: Sp.lg),
            Text(
              title,
              style: AppText.display(22, color: AppColors.white),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: AppText.body(12.5, color: AppColors.heroSub),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmLogout(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTheme.radiusCard),
        ),
        title: Text(
          'Log out of Admin Portal?',
          style: AppText.display(17, color: AppColors.textPrimary),
        ),
        content: Text(
          'You will return to the shared Sign In screen.',
          style: AppText.body(13, color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text('Cancel',
                style: AppText.body(13, color: AppColors.textMuted)),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(
              'Log out',
              style: AppText.body(13,
                  color: AppColors.invalid, weight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
    if (ok == true && context.mounted) {
      context.go('/signin');
    }
  }
}

/// Standard white card wrapper used across Admin screens.
class AdminCard extends StatelessWidget {
  const AdminCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(Sp.lg),
  });

  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppTheme.radiusCard),
        border: Border.all(color: AppColors.border),
      ),
      child: child,
    );
  }
}

/// Compact pill badge used for status & role labels.
class AdminBadge extends StatelessWidget {
  const AdminBadge({
    super.key,
    required this.label,
    required this.textColor,
    required this.bgColor,
    this.borderColor,
  });

  final String label;
  final Color textColor;
  final Color bgColor;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(AppTheme.radiusPill),
        border: borderColor != null ? Border.all(color: borderColor!) : null,
      ),
      child: Text(
        label,
        style: AppText.body(10.5, color: textColor, weight: FontWeight.w700),
      ),
    );
  }
}
