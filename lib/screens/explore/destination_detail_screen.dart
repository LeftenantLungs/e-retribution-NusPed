import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme.dart';
import '../../components/app_icon.dart';
import '../../components/primary_button.dart';
import '../../data/app_state.dart';
import '../../data/places.dart';

/// Screen 05b · Destination Detail (UC-05 — Full-Bleed Hero + 3 Neutral Info Tiles).
class DestinationDetailScreen extends StatelessWidget {
  const DestinationDetailScreen({super.key, required this.placeId});

  final String placeId;

  @override
  Widget build(BuildContext context) {
    final place = findDestinationById(placeId);
    final topInset = MediaQuery.paddingOf(context).top;
    final state = AppState.instance;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
      ),
      child: Scaffold(
        backgroundColor: AppColors.white,
        body: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Full-bleed Hero Image + Top Floating Bar
              SizedBox(
                height: 248 + topInset,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.asset(
                      place.imageAsset,
                      fit: BoxFit.cover,
                    ),
                    const DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          stops: [0.0, 0.35, 1.0],
                          colors: [
                            Color(0xB80B1A22),
                            Color(0x1A0B1A22),
                            Color(0x9E0B1A22),
                          ],
                        ),
                      ),
                    ),
                    SafeArea(
                      bottom: false,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _OverlayCircleIcon(
                              onTap: () => context.canPop()
                                  ? context.pop()
                                  : context.go('/explore'),
                              child: const AppSvgIcon(
                                'arrow_back',
                                size: 18,
                                color: AppColors.white,
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.only(top: 9),
                              child: Text(
                                'NUSA PENIDA',
                                style: AppText.display(
                                  13,
                                  color: AppColors.white,
                                  letterSpacing: 1.3,
                                ),
                              ),
                            ),
                            ListenableBuilder(
                              listenable: state,
                              builder: (context, _) {
                                final saved =
                                    state.bookmarkedPlaceIds.contains(place.id);
                                return _OverlayCircleIcon(
                                  onTap: () => state.toggleBookmark(place.id),
                                  active: saved,
                                  child: AppSvgIcon(
                                    'bookmark',
                                    size: 17,
                                    color: saved
                                        ? AppColors.heroTint
                                        : AppColors.white,
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Elevated White Sheet
              Transform.translate(
                offset: const Offset(0, -24),
                child: Container(
                  decoration: const BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(AppTheme.radiusSheet),
                    ),
                  ),
                  padding: const EdgeInsets.fromLTRB(Sp.xl, 24, Sp.xl, Sp.lg),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        place.name,
                        style: AppText.display(
                          24,
                          color: AppColors.textPrimary,
                          height: 1.2,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          const AppSvgIcon(
                            'clock',
                            size: 16,
                            color: AppColors.textSecondary,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            place.bestTimeDetail,
                            style: AppText.body(
                              13,
                              color: AppColors.textSlate,
                              weight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          const AppSvgIcon(
                            'map_pin',
                            size: 16,
                            color: AppColors.textSecondary,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              place.locationDetail,
                              style: AppText.body(
                                13,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 22),

                      // 3 Neutral Info Tiles
                      Row(
                        children: [
                          const Expanded(
                            child: _InfoTile(
                              svgIcon: 'shield_valid',
                              label: 'Entry Pass',
                              value: 'Included',
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _InfoTile(
                              svgIcon: 'clock',
                              label: 'Trail Time',
                              value: place.trailTime,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _InfoTile(
                              svgIcon: 'visitors',
                              label: 'Access',
                              value: place.accessType,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 24),
                      Text(
                        'About & Safety Tips',
                        style:
                            AppText.display(16, color: AppColors.textPrimary),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        place.description,
                        style: AppText.body(
                          13,
                          color: AppColors.textSecondary,
                          height: 1.55,
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Retribution notice pill
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 13),
                        decoration: BoxDecoration(
                          color: AppColors.alabaster,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Text(
                          'Single island pass covers entry · From Rp 15,000',
                          style: AppText.body(
                            12,
                            color: AppColors.textSlate,
                            weight: FontWeight.w500,
                          ),
                        ),
                      ),
                      const SizedBox(height: 22),

                      PrimaryButton(
                        text: 'Book Island Pass',
                        onPressed: () => context.go('/book'),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OverlayCircleIcon extends StatelessWidget {
  const _OverlayCircleIcon({
    required this.child,
    required this.onTap,
    this.active = false,
  });

  final Widget child;
  final VoidCallback onTap;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: active
              ? AppColors.marineSlate.withValues(alpha: 0.9)
              : AppColors.inkAbyss.withValues(alpha: 0.55),
          shape: BoxShape.circle,
        ),
        alignment: Alignment.center,
        child: child,
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  const _InfoTile({
    required this.svgIcon,
    required this.label,
    required this.value,
  });

  final String svgIcon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
      decoration: BoxDecoration(
        color: AppColors.mistNeutral,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          AppSvgIcon(svgIcon, size: 20, color: AppColors.marineSlate),
          const SizedBox(height: 8),
          Text(
            label,
            style: AppText.body(
              11,
              color: AppColors.textMuted,
              weight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            value,
            textAlign: TextAlign.center,
            style: AppText.display(12, color: AppColors.textPrimary),
          ),
        ],
      ),
    );
  }
}
