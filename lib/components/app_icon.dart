import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../app/theme.dart';

/// Renders one of the exact 32 Figma vector icons from `assets/icons/`.
class AppSvgIcon extends StatelessWidget {
  const AppSvgIcon(
    this.name, {
    super.key,
    this.size = 20,
    this.color = AppColors.marineSlate,
  });

  final String name;
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SvgPicture.asset(
      'assets/icons/$name.svg',
      width: size,
      height: size,
      colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
    );
  }
}

/// Exact geometric cliff-and-wave emblem + NUSA PENIDA wordmark from Figma `00 · Brand Kit`.
class BrandMarkRow extends StatelessWidget {
  const BrandMarkRow({
    super.key,
    this.onDark = true,
    this.emblemSize = 26,
    this.subtitle,
  });

  final bool onDark;
  final double emblemSize;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SvgPicture.asset(
          onDark
              ? 'assets/logos/brand_emblem_dark.svg'
              : 'assets/logos/brand_emblem_light.svg',
          width: emblemSize,
          height: emblemSize,
        ),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'NUSA PENIDA',
              style: AppText.display(
                13,
                color: onDark ? AppColors.heroText : AppColors.marineSlate,
                weight: FontWeight.w700,
                letterSpacing: 1.2,
              ),
            ),
            if (subtitle != null)
              Text(
                subtitle!,
                style: AppText.body(
                  9.5,
                  color: onDark ? AppColors.heroAccent : AppColors.textMuted,
                  weight: FontWeight.w600,
                  letterSpacing: 1.0,
                ),
              ),
          ],
        ),
      ],
    );
  }
}

/// Centered dark-header wordmark used on Booking, Ticket, and Profile headers.
class BrandCenterWordmark extends StatelessWidget {
  const BrandCenterWordmark({super.key});

  @override
  Widget build(BuildContext context) {
    return Text(
      'NUSA PENIDA',
      textAlign: TextAlign.center,
      style: AppText.display(
        12,
        color: AppColors.heroSub,
        weight: FontWeight.w700,
        letterSpacing: 1.3,
      ),
    );
  }
}
