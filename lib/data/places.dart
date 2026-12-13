class Place {
  const Place({
    required this.region,
    required this.name,
    required this.bestTime,
    required this.tipLine1,
    required this.tipLine2,
    required this.category,
    required this.shortNote,
  });

  final String region;
  final String name;
  final String bestTime;
  final String tipLine1;
  final String tipLine2;
  final String category;
  final String shortNote;
}

const List<Place> islandPlaces = [
  Place(
    region: 'WEST COAST',
    name: 'Kelingking Beach',
    bestTime: 'Best before 9 AM',
    tipLine1: 'Wear grippy shoes.',
    tipLine2: 'Enjoy from the viewpoint.',
    category: 'Beaches',
    shortNote: 'Go early · cliffside views',
  ),
  Place(
    region: 'EAST COAST',
    name: 'Diamond Beach',
    bestTime: 'Best 7–9 AM',
    tipLine1: 'Steep stairs; bring water.',
    tipLine2: 'Check sea conditions.',
    category: 'Beaches',
    shortNote: 'Morning light · steep stairs',
  ),
  Place(
    region: 'WEST COAST',
    name: "Angel's Billabong",
    bestTime: 'Check low tide',
    tipLine1: 'Stay out of rough water.',
    tipLine2: 'Follow local safety signs.',
    category: 'Nature',
    shortNote: 'Low tide · natural pool',
  ),
];
