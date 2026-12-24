import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme.dart';
import '../../components/app_icon.dart';
import '../../data/app_state.dart';
import '../../data/places.dart';

/// Screen 04 · Home — Discover Nusa Penida (UC-05 — Split-Tone Atmospheric Concept).
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const _categories = ['All', 'Beaches', 'Cliffs', 'Nature', 'Culture'];
  String _selectedCategory = 'All';
  String _query = '';

  List<DestinationPlace> get _filteredDestinations {
    final q = _query.trim().toLowerCase();
    return kDestinations.where((place) {
      final matchesCat =
          _selectedCategory == 'All' || place.category == _selectedCategory;
      final matchesQ = q.isEmpty ||
          place.name.toLowerCase().contains(q) ||
          place.locationDetail.toLowerCase().contains(q) ||
          place.safetyTip.toLowerCase().contains(q);
      return matchesCat && matchesQ;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.paddingOf(context).top;
    final state = AppState.instance;
    final places = _filteredDestinations;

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
              // Atmospheric Dark Hero + Floating Search Pill straddling seam
              Stack(
                clipBehavior: Clip.none,
                children: [
                  SizedBox(
                    height: 248 + topInset,
                    width: double.infinity,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Image.asset(
                          'assets/images/kelingking_beach.jpg',
                          fit: BoxFit.cover,
                        ),
                        // Left-heavy directional dark scrim revealing cliff on right
                        const DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.centerLeft,
                              end: Alignment.centerRight,
                              stops: [0.0, 0.52, 1.0],
                              colors: [
                                Color(0xF00B1A22),
                                Color(0xB80B1A22),
                                Color(0x570B1A22),
                              ],
                            ),
                          ),
                        ),
                        const DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              stops: [0.0, 0.6, 1.0],
                              colors: [
                                Color(0xA60B1A22),
                                Color(0x260B1A22),
                                Color(0xEB0B1A22),
                              ],
                            ),
                          ),
                        ),
                        SafeArea(
                          bottom: false,
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(
                                Sp.xl, 10, Sp.xl, 44),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    const BrandMarkRow(onDark: true),
                                    const Spacer(),
                                    _CircleHeroBtn(
                                      onTap: () {
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
                                          const SnackBar(
                                            content: Text(
                                              'All island ports are open today.',
                                            ),
                                          ),
                                        );
                                      },
                                      child: const AppSvgIcon(
                                        'notification',
                                        size: 17,
                                        color: AppColors.heroText,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    ListenableBuilder(
                                      listenable: state,
                                      builder: (context, _) => GestureDetector(
                                        onTap: () => context.go('/profile'),
                                        child: Container(
                                          width: 34,
                                          height: 34,
                                          decoration: BoxDecoration(
                                            color: AppColors.avatarDark,
                                            shape: BoxShape.circle,
                                            border: Border.all(
                                              color: AppColors.white
                                                  .withValues(alpha: 0.2),
                                            ),
                                          ),
                                          alignment: Alignment.center,
                                          child: Text(
                                            state.initials,
                                            style: AppText.display(
                                              11,
                                              color: AppColors.heroText,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const Spacer(),
                                Text(
                                  'Discover\nNusa Penida',
                                  style: AppText.display(
                                    30,
                                    color: AppColors.white,
                                    height: 1.13,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Official island pass &\ntourism e-retribution.',
                                  style: AppText.body(
                                    13,
                                    color: AppColors.heroSub,
                                    height: 1.38,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Light rounded sheet cap overlapping bottom of hero
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: Container(
                      height: 26,
                      decoration: const BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(AppTheme.radiusSheet),
                        ),
                      ),
                    ),
                  ),
                  // Floating Pill Search Bar straddling the dark-to-light seam
                  Positioned(
                    left: Sp.xl,
                    right: Sp.xl,
                    bottom: -14,
                    child: Container(
                      height: 46,
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(23),
                        border: Border.all(color: AppColors.border),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF0A1A26)
                                .withValues(alpha: 0.12),
                            blurRadius: 16,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          const SizedBox(width: 16),
                          const AppSvgIcon(
                            'search',
                            size: 18,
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
                                hintText: 'Search destinations, ports, tips...',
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
                          IconButton(
                            onPressed: () => context.go('/explore'),
                            icon: const AppSvgIcon(
                              'filter',
                              size: 18,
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

              // Category Filter Pills
              SizedBox(
                height: 34,
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: Sp.xl),
                  scrollDirection: Axis.horizontal,
                  itemCount: _categories.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final label = _categories[index];
                    final active = label == _selectedCategory;
                    return GestureDetector(
                      onTap: () => setState(() => _selectedCategory = label),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 160),
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: active
                              ? AppColors.marineSlate
                              : AppColors.mistNeutral,
                          borderRadius: BorderRadius.circular(17),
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

              const SizedBox(height: 18),

              // Official Retribution Rates Card (UC-05 — Synced Domestic Child Rp 10,000)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: Sp.xl),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.alabaster,
                    borderRadius: BorderRadius.circular(AppTheme.radiusCard),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          const AppSvgIcon(
                            'shield_valid',
                            size: 18,
                            color: AppColors.marineSlate,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Official Retribution Rates',
                              style: AppText.display(
                                14,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                          Text(
                            'IDR / person',
                            style: AppText.body(
                              11,
                              color: AppColors.textMuted,
                              weight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            flex: 5,
                            child: Text(
                              'VISITOR',
                              style: AppText.body(
                                10,
                                color: AppColors.textMuted,
                                weight: FontWeight.w600,
                              ),
                            ),
                          ),
                          Expanded(
                            flex: 4,
                            child: Text(
                              'ADULT (12+)',
                              style: AppText.body(
                                10,
                                color: AppColors.textMuted,
                                weight: FontWeight.w600,
                              ),
                            ),
                          ),
                          Expanded(
                            flex: 4,
                            child: Text(
                              'CHILD (2–11)',
                              style: AppText.body(
                                10,
                                color: AppColors.textMuted,
                                weight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 8),
                        child: Divider(height: 1, color: AppColors.border),
                      ),
                      const _RateRow(
                        label: 'Domestic',
                        adult: 'Rp 15,000',
                        childPrice: 'Rp 10,000',
                      ),
                      const SizedBox(height: 10),
                      const _RateRow(
                        label: 'Foreign',
                        adult: 'Rp 25,000',
                        childPrice: 'Rp 15,000',
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 22),

              // Featured Destinations Header
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: Sp.xl),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        'Featured Destinations',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style:
                            AppText.display(16, color: AppColors.textPrimary),
                      ),
                    ),
                    const SizedBox(width: 8),
                    GestureDetector(
                      onTap: () => context.go('/explore'),
                      child: Text(
                        'See all',
                        style: AppText.body(
                          12,
                          color: AppColors.coastalAccent,
                          weight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 14),

              // Horizontal Destination Cards
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: Sp.xl),
                child: Column(
                  children: [
                    for (final place in places.take(3)) ...[
                      _FeaturedDestinationCard(
                        place: place,
                        onTap: () => context.push('/explore/${place.id}'),
                        onCtaTap: () {
                          if (place.id == 'kelingking') {
                            context.go('/book');
                          } else {
                            context.push('/explore/${place.id}');
                          }
                        },
                      ),
                      const SizedBox(height: 12),
                    ],
                    if (places.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 24),
                        child: Text(
                          'No destinations match your filter.',
                          style: AppText.body(13, color: AppColors.textMuted),
                        ),
                      ),
                  ],
                ),
              ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}

class _CircleHeroBtn extends StatelessWidget {
  const _CircleHeroBtn({required this.child, required this.onTap});

  final Widget child;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          color: AppColors.harborSlate.withValues(alpha: 0.75),
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.white.withValues(alpha: 0.16)),
        ),
        alignment: Alignment.center,
        child: child,
      ),
    );
  }
}

class _RateRow extends StatelessWidget {
  const _RateRow({
    required this.label,
    required this.adult,
    required this.childPrice,
  });

  final String label;
  final String adult;
  final String childPrice;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          flex: 5,
          child: Text(
            label,
            style: AppText.body(
              13,
              color: AppColors.textPrimary,
              weight: FontWeight.w600,
            ),
          ),
        ),
        Expanded(
          flex: 4,
          child: Text(
            adult,
            style: AppText.display(
              13,
              color: AppColors.marineSlate,
              weight: FontWeight.w700,
            ),
          ),
        ),
        Expanded(
          flex: 4,
          child: Text(
            childPrice,
            style: AppText.display(
              13,
              color: AppColors.textSecondary,
              weight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

class _FeaturedDestinationCard extends StatelessWidget {
  const _FeaturedDestinationCard({
    required this.place,
    required this.onTap,
    required this.onCtaTap,
  });

  final DestinationPlace place;
  final VoidCallback onTap;
  final VoidCallback onCtaTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(AppTheme.radiusCard),
          border: Border.all(color: AppColors.border),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF0D1F2E).withValues(alpha: 0.05),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.asset(
                place.imageAsset,
                width: 88,
                height: 84,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    place.name,
                    style: AppText.display(15, color: AppColors.textPrimary),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    place.locationDetail.replaceAll(', Nusa Penida', ''),
                    style: AppText.body(11, color: AppColors.textMuted),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    place.shortMeta,
                    style: AppText.body(11, color: AppColors.textMuted),
                  ),
                  const SizedBox(height: 8),
                  GestureDetector(
                    onTap: onCtaTap,
                    child: Container(
                      height: 26,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        color: AppColors.softCoastalTint,
                        borderRadius: BorderRadius.circular(13),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              place.homeCtaLabel,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppText.body(
                                11,
                                color: AppColors.marineSlate,
                                weight: FontWeight.w600,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          const AppSvgIcon(
                            'arrow_right',
                            size: 14,
                            color: AppColors.marineSlate,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
