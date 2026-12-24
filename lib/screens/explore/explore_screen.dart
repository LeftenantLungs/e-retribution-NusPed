import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme.dart';
import '../../components/app_icon.dart';
import '../../components/language_toggle.dart';
import '../../data/places.dart';

/// Screen 05 · Explore Destinations (UC-05).
class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  static const _filters = ['All places', 'Beaches', 'Nature', 'Culture'];
  String _selected = 'All places';
  String _query = '';

  List<DestinationPlace> get _items {
    final q = _query.trim().toLowerCase();
    return kDestinations.where((p) {
      final matchesFilter = _selected == 'All places' ||
          p.category == _selected ||
          (_selected == 'Beaches' && p.category == 'Cliffs');
      final matchesQuery = q.isEmpty ||
          p.name.toLowerCase().contains(q) ||
          p.region.toLowerCase().contains(q) ||
          p.safetyTip.toLowerCase().contains(q);
      return matchesFilter && matchesQuery;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final items = _items;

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
              // Dark header + floating search pill straddling seam
              Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    color: AppColors.inkAbyss,
                    child: SafeArea(
                      bottom: false,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(
                            Sp.xl, 10, Sp.xl, 52),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                BrandMarkRow(onDark: true),
                                LanguageToggle(onDark: true),
                              ],
                            ),
                            const SizedBox(height: 18),
                            Text(
                              'Explore the Island',
                              style: AppText.display(
                                24,
                                color: AppColors.white,
                                height: 1.2,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Official destination guide & visitor safety tips.',
                              style: AppText.body(
                                12,
                                color: AppColors.heroMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: Container(
                      height: 24,
                      decoration: const BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(AppTheme.radiusSheet),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    left: Sp.xl,
                    right: Sp.xl,
                    bottom: -14,
                    child: Container(
                      height: 44,
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(color: AppColors.border),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF0A1A26)
                                .withValues(alpha: 0.1),
                            blurRadius: 14,
                            offset: const Offset(0, 5),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          const SizedBox(width: 15),
                          const AppSvgIcon(
                            'search',
                            size: 17,
                            color: AppColors.textMuted,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: TextField(
                              onChanged: (v) => setState(() => _query = v),
                              style: AppText.body(
                                13,
                                color: AppColors.textPrimary,
                              ),
                              decoration: InputDecoration(
                                hintText: 'Where would you like to go?',
                                hintStyle: AppText.body(
                                  13,
                                  color: AppColors.textMuted,
                                ),
                                border: InputBorder.none,
                                enabledBorder: InputBorder.none,
                                focusedBorder: InputBorder.none,
                                filled: false,
                                isDense: true,
                                contentPadding: EdgeInsets.zero,
                              ),
                            ),
                          ),
                          const Padding(
                            padding: EdgeInsets.only(right: 14),
                            child: AppSvgIcon(
                              'filter',
                              size: 17,
                              color: AppColors.marineSlate,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 28),

              // Filter Chips
              SizedBox(
                height: 32,
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: Sp.xl),
                  scrollDirection: Axis.horizontal,
                  itemCount: _filters.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final label = _filters[index];
                    final active = label == _selected;
                    return GestureDetector(
                      onTap: () => setState(() => _selected = label),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: active
                              ? AppColors.marineSlate
                              : AppColors.mistNeutral,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Text(
                          label,
                          style: AppText.body(
                            12,
                            color: active
                                ? AppColors.white
                                : AppColors.textSlate,
                            weight: active ? FontWeight.w600 : FontWeight.w500,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(height: 16),

              // Destination Guide Cards
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: Sp.xl),
                child: Column(
                  children: [
                    for (final spot in items) ...[
                      GestureDetector(
                        onTap: () => context.push('/explore/${spot.id}'),
                        child: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppColors.white,
                            borderRadius:
                                BorderRadius.circular(AppTheme.radiusCard),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Row(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: Image.asset(
                                  spot.imageAsset,
                                  width: 96,
                                  height: 94,
                                  fit: BoxFit.cover,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      spot.region,
                                      style: AppText.body(
                                        10,
                                        color: AppColors.coastalAccent,
                                        weight: FontWeight.w600,
                                        letterSpacing: 0.8,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      spot.name,
                                      style: AppText.display(
                                        15,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      spot.bestTime,
                                      style: AppText.body(
                                        11,
                                        color: AppColors.textSecondary,
                                        weight: FontWeight.w500,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      spot.safetyTip,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppText.body(
                                        11,
                                        color: AppColors.textMuted,
                                        height: 1.35,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                    if (items.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 32),
                        child: Text(
                          'No places match your search.',
                          style: AppText.body(13, color: AppColors.textMuted),
                        ),
                      ),
                  ],
                ),
              ),

              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}
