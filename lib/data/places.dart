class DestinationPlace {
  const DestinationPlace({
    required this.id,
    required this.name,
    required this.region,
    required this.locationDetail,
    required this.category,
    required this.bestTime,
    required this.bestTimeDetail,
    required this.trailTime,
    required this.accessType,
    required this.shortMeta,
    required this.safetyTip,
    required this.description,
    required this.imageAsset,
    required this.homeCtaLabel,
    this.featured = false,
  });

  final String id;
  final String name;
  final String region;
  final String locationDetail;
  final String category;
  final String bestTime;
  final String bestTimeDetail;
  final String trailTime;
  final String accessType;
  final String shortMeta;
  final String safetyTip;
  final String description;
  final String imageAsset;
  final String homeCtaLabel;
  final bool featured;
}

const List<DestinationPlace> kDestinations = [
  DestinationPlace(
    id: 'kelingking',
    name: 'Kelingking Beach',
    region: 'WEST COAST',
    locationDetail: 'West Coast · Bunga Mekar, Nusa Penida',
    category: 'Cliffs',
    bestTime: 'Best before 9 AM',
    bestTimeDetail: 'Best Time · 07:00 – 09:00 WITA',
    trailTime: '~45 min',
    accessType: 'Viewpoint',
    shortMeta: 'Best before 9 AM · Viewpoint',
    safetyTip: 'Wear grippy shoes. Enjoy from the cliff viewpoint.',
    description:
        'Iconic limestone coastal ridge overlooking clear turquoise waters. Included in your official Nusa Penida island retribution pass. Wear grippy footwear, carry drinking water, and stay behind cliff guardrails.',
    imageAsset: 'assets/images/kelingking_beach.jpg',
    homeCtaLabel: 'Book Island Pass · From Rp 15k',
    featured: true,
  ),
  DestinationPlace(
    id: 'diamond',
    name: 'Diamond Beach',
    region: 'EAST COAST',
    locationDetail: 'East Coast · Pejukutan, Nusa Penida',
    category: 'Beaches',
    bestTime: 'Best 7–9 AM',
    bestTimeDetail: 'Best Time · 07:00 – 09:00 WITA',
    trailTime: '~25 min',
    accessType: 'Cliff Stairs',
    shortMeta: 'Morning light · Steep steps',
    safetyTip: 'Steep limestone stairs; bring water & check sea.',
    description:
        'Dramatic diamond-shaped sea stack and white sandy cove reached via hand-carved limestone steps. Included in your official Nusa Penida island pass. Watch your footing on the stairway and avoid strong ocean rip currents.',
    imageAsset: 'assets/images/diamond_beach.jpg',
    homeCtaLabel: 'Explore Details · Included',
    featured: true,
  ),
  DestinationPlace(
    id: 'billabong',
    name: "Angel's Billabong",
    region: 'WEST COAST',
    locationDetail: 'West Coast · Sakti, Nusa Penida',
    category: 'Nature',
    bestTime: 'Low tide only',
    bestTimeDetail: 'Best Time · Low Tide · 08:00 – 10:30 WITA',
    trailTime: '~10 min',
    accessType: 'Tide Pool',
    shortMeta: 'Low tide · Natural tide pool',
    safetyTip: 'Stay out of rough swell. Follow local safety signs.',
    description:
        'Natural emerald-turquoise infinity tide pool framed by volcanic limestone cliffs. Safe to observe during calm low tide; always follow local rangers and stay clear of the outer cliff ledge when swell rises.',
    imageAsset: 'assets/images/angels_billabong.jpg',
    homeCtaLabel: 'Explore Details · Included',
    featured: true,
  ),
  DestinationPlace(
    id: 'broken',
    name: 'Broken Beach (Pasih Uug)',
    region: 'WEST COAST',
    locationDetail: 'West Coast · Bunga Mekar, Nusa Penida',
    category: 'Nature',
    bestTime: 'Morning · Clear sky',
    bestTimeDetail: 'Best Time · 08:00 – 11:00 WITA',
    trailTime: '~15 min',
    accessType: 'Cliff Loop',
    shortMeta: 'Natural coastal arch · Walking loop',
    safetyTip: 'Walk along the marked rim trail; keep away from edges.',
    description:
        'Circular coastal cavern with a sweeping natural stone arch where the Indian Ocean flows into a calm turquoise cove. An easy scenic walking loop connects directly from Angel\'s Billabong.',
    imageAsset: 'assets/images/broken_beach.jpg',
    homeCtaLabel: 'Explore Details · Included',
    featured: false,
  ),
  DestinationPlace(
    id: 'crystal',
    name: 'Crystal Bay',
    region: 'WEST COAST',
    locationDetail: 'West Coast · Sakti, Nusa Penida',
    category: 'Beaches',
    bestTime: 'Afternoon · Sunset',
    bestTimeDetail: 'Best Time · 15:00 – 18:00 WITA',
    trailTime: '~5 min',
    accessType: 'Direct Beach',
    shortMeta: 'Calm sandy cove · Snorkeling',
    safetyTip: 'Calm sandy cove ideal for snorkeling & swimming.',
    description:
        'Sheltered palm-lined bay with clear turquoise water, vibrant coral reefs, and sunset views facing Nusa Ceningan. Easy flat road access right to the beachfront.',
    imageAsset: 'assets/images/crystal_bay.jpg',
    homeCtaLabel: 'Explore Details · Included',
    featured: false,
  ),
];

DestinationPlace findDestinationById(String id) {
  return kDestinations.firstWhere(
    (p) => p.id == id,
    orElse: () => kDestinations.first,
  );
}
