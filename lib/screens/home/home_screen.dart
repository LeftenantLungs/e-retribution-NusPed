import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../app/strings.dart';
import '../../app/theme.dart';
import '../../components/image_placeholder.dart';
import '../../components/primary_button.dart';
import '../../components/section_card.dart';
import '../../data/places.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final featured = islandPlaces.take(2).toList();

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(Sp.lg),
        children: [
          const Text(
            S.welcomeLabel,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.2,
              color: AppColors.midGrey,
            ),
          ),
          const SizedBox(height: Sp.xs),
          Text(
            S.homeHeadline,
            style: t.headlineMedium?.copyWith(
              fontWeight: FontWeight.w800,
              color: AppColors.black,
            ),
          ),
          const SizedBox(height: Sp.lg),
          _HeroCard(),
          const SizedBox(height: Sp.md),
          const _SeasonBannerCard(),
          const SizedBox(height: Sp.md),
          const _RetributionCard(),
          const SizedBox(height: Sp.xl),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                S.paradiseTitle,
                style: t.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: AppColors.black,
                ),
              ),
              TextButton(
                onPressed: () => context.go('/explore'),
                child: const Text(
                  S.seeAll,
                  style: TextStyle(
                    color: AppColors.darkGrey,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: Sp.sm),
          SizedBox(
            height: 210,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: featured.length,
              separatorBuilder: (_, __) => const SizedBox(width: Sp.md),
              itemBuilder: (_, i) => _DestinationCard(place: featured[i]),
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const ImagePlaceholder(height: 150, label: S.homeHeroTag),
          const SizedBox(height: Sp.md),
          const Text(
            S.homeHeroTag,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.2,
              color: AppColors.midGrey,
            ),
          ),
          const SizedBox(height: Sp.xs),
          Text(
            S.homeHeroText,
            style: t.titleLarge?.copyWith(
              fontWeight: FontWeight.w700,
              color: AppColors.black,
            ),
          ),
          const SizedBox(height: Sp.lg),
          PrimaryButton(
            text: S.bookVisitButton,
            onPressed: () {},
          ),
        ],
      ),
    );
  }
}

class _SeasonBannerCard extends StatelessWidget {
  const _SeasonBannerCard();

  @override
  Widget build(BuildContext context) {
    return const SectionCard(
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  S.seasonBannerTitle,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.black,
                  ),
                ),
                SizedBox(height: Sp.xs),
                Text(
                  S.seasonBannerSubtitle,
                  style: TextStyle(fontSize: 13, color: AppColors.midGrey),
                ),
              ],
            ),
          ),
          Icon(Icons.info_outline, color: AppColors.midGrey),
        ],
      ),
    );
  }
}

class _RetributionCard extends StatelessWidget {
  const _RetributionCard();

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            S.retributionTitle,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.black,
            ),
          ),
          const SizedBox(height: Sp.xs),
          const Text(
            S.retributionSubtitle,
            style: TextStyle(fontSize: 12, color: AppColors.midGrey),
          ),
          const SizedBox(height: Sp.md),
          Table(
            border: const TableBorder(
              horizontalInside: BorderSide(color: AppColors.lightGrey),
            ),
            columnWidths: const {
              0: FlexColumnWidth(1.4),
              1: FlexColumnWidth(1),
              2: FlexColumnWidth(1),
            },
            children: [
              _tableRow(S.colVisitor, S.colAdult, S.colChild, isHeader: true),
              _tableRow(S.rowDomestic, '15,000', '5,000'),
              _tableRow(S.rowForeign, '25,000', '15,000'),
            ],
          ),
        ],
      ),
    );
  }

  TableRow _tableRow(String c1, String c2, String c3, {bool isHeader = false}) {
    final style = TextStyle(
      fontSize: isHeader ? 12 : 14,
      fontWeight: isHeader ? FontWeight.w700 : FontWeight.w500,
      color: isHeader ? AppColors.midGrey : AppColors.black,
    );
    Widget cell(String text, {TextAlign align = TextAlign.left}) => Padding(
          padding: const EdgeInsets.symmetric(vertical: Sp.sm),
          child: Text(text, textAlign: align, style: style),
        );
    return TableRow(children: [
      cell(c1),
      cell(c2, align: TextAlign.right),
      cell(c3, align: TextAlign.right),
    ]);
  }
}

class _DestinationCard extends StatelessWidget {
  const _DestinationCard({required this.place});

  final Place place;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 220,
      child: SectionCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ImagePlaceholder(height: 108, label: place.region),
            const SizedBox(height: Sp.sm),
            Text(
              place.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: AppColors.black,
              ),
            ),
            const SizedBox(height: Sp.xs),
            Text(
              place.shortNote,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 12, color: AppColors.midGrey),
            ),
          ],
        ),
      ),
    );
  }
}
