import 'package:material_ui/material_ui.dart';

import '../../app/strings.dart';
import '../../app/theme.dart';
import '../../components/filter_chip_row.dart';
import '../../components/image_placeholder.dart';
import '../../components/section_card.dart';
import '../../data/places.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  static const _categories = [
    S.filterAll,
    S.filterBeaches,
    S.filterNature,
  ];

  final _searchController = TextEditingController();
  String _selectedCategory = S.filterAll;
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Place> get _filteredPlaces {
    final q = _query.trim().toLowerCase();
    return islandPlaces.where((p) {
      final matchesCategory =
          _selectedCategory == S.filterAll || p.category == _selectedCategory;
      final matchesQuery = q.isEmpty || p.name.toLowerCase().contains(q);
      return matchesCategory && matchesQuery;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final places = _filteredPlaces;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(Sp.lg),
        children: [
          Text(
            S.exploreTitle,
            style: t.headlineMedium?.copyWith(
              fontWeight: FontWeight.w800,
              color: AppColors.black,
            ),
          ),
          const SizedBox(height: Sp.xs),
          Text(
            S.exploreSubtitle,
            style: t.bodyMedium?.copyWith(color: AppColors.midGrey),
          ),
          const SizedBox(height: Sp.lg),
          TextField(
            controller: _searchController,
            onChanged: (v) => setState(() => _query = v),
            decoration: const InputDecoration(
              hintText: S.searchPlacesHint,
              prefixIcon: Icon(Icons.search, color: AppColors.midGrey),
            ),
          ),
          const SizedBox(height: Sp.md),
          FilterChipRow(
            options: _categories,
            selected: _selectedCategory,
            onSelected: (c) => setState(() => _selectedCategory = c),
          ),
          const SizedBox(height: Sp.lg),
          if (places.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: Sp.xxl),
              child: Center(
                child: Text(
                  S.noPlacesMatch,
                  style: TextStyle(color: AppColors.midGrey),
                ),
              ),
            )
          else
            for (final place in places) ...[
              _PlaceCard(place: place),
              const SizedBox(height: Sp.md),
            ],
        ],
      ),
    );
  }
}

class _PlaceCard extends StatelessWidget {
  const _PlaceCard({required this.place});

  final Place place;

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 108,
            child: ImagePlaceholder(height: 112, label: place.category),
          ),
          const SizedBox(width: Sp.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  place.region,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.0,
                    color: AppColors.midGrey,
                  ),
                ),
                const SizedBox(height: Sp.xs),
                Text(
                  place.name,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.black,
                  ),
                ),
                const SizedBox(height: Sp.xs),
                Text(
                  place.bestTime,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.darkGrey,
                  ),
                ),
                const SizedBox(height: Sp.sm),
                Text(
                  place.tipLine1,
                  style: const TextStyle(fontSize: 12, color: AppColors.midGrey),
                ),
                Text(
                  place.tipLine2,
                  style: const TextStyle(fontSize: 12, color: AppColors.midGrey),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
