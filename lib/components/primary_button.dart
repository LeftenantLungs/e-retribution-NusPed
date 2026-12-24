import 'package:material_ui/material_ui.dart';

import '../app/theme.dart';
import 'app_icon.dart';

/// Full-width pill CTA button (`#0F2D3D`, radius 25, drop shadow, right chevron)
/// matching the redesigned Figma spec.
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.text,
    this.onPressed,
    this.showChevron = true,
    this.leadingSvgIcon,
    this.height = 50,
  });

  final String text;
  final VoidCallback? onPressed;
  final bool showChevron;
  final String? leadingSvgIcon;
  final double height;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(height / 2),
        boxShadow: enabled
            ? [
                BoxShadow(
                  color: const Color(0xFF0D2433).withValues(alpha: 0.18),
                  blurRadius: 14,
                  offset: const Offset(0, 6),
                ),
              ]
            : null,
      ),
      child: Material(
        color: enabled ? AppColors.marineSlate : AppColors.border,
        borderRadius: BorderRadius.circular(height / 2),
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(height / 2),
          child: SizedBox(
            height: height,
            width: double.infinity,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: showChevron ? 24 : 8,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (leadingSvgIcon != null) ...[
                          AppSvgIcon(
                            leadingSvgIcon!,
                            size: 16,
                            color:
                                enabled ? AppColors.white : AppColors.textMuted,
                          ),
                          const SizedBox(width: 8),
                        ],
                        Flexible(
                          child: Text(
                            text,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppText.display(
                              14,
                              color: enabled
                                  ? AppColors.white
                                  : AppColors.textMuted,
                              weight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (showChevron)
                    Align(
                      alignment: Alignment.centerRight,
                      child: AppSvgIcon(
                        'chevron',
                        size: 18,
                        color: enabled ? AppColors.white : AppColors.textMuted,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Secondary outlined pill button (`#FFFFFF`, hairline border `#CBD5E1`).
class SecondaryPillButton extends StatelessWidget {
  const SecondaryPillButton({
    super.key,
    required this.text,
    this.onPressed,
    this.leadingSvgIcon,
    this.foregroundColor = AppColors.marineSlate,
    this.backgroundColor = AppColors.white,
    this.borderColor = AppColors.borderStrong,
    this.height = 48,
  });

  final String text;
  final VoidCallback? onPressed;
  final String? leadingSvgIcon;
  final Color foregroundColor;
  final Color backgroundColor;
  final Color? borderColor;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: backgroundColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(height / 2),
        side: borderColor != null
            ? BorderSide(color: borderColor!, width: 1.1)
            : BorderSide.none,
      ),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(height / 2),
        child: SizedBox(
          height: height,
          width: double.infinity,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (leadingSvgIcon != null) ...[
                  AppSvgIcon(
                    leadingSvgIcon!,
                    size: 17,
                    color: foregroundColor,
                  ),
                  const SizedBox(width: 8),
                ],
                Flexible(
                  child: Text(
                    text,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.display(
                      13.5,
                      color: foregroundColor,
                      weight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
