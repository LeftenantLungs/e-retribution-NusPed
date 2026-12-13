class UserProfile {
  const UserProfile({
    required this.fullName,
    required this.email,
    required this.nationality,
    required this.passportId,
  });

  final String fullName;
  final String email;
  final String nationality;
  final String passportId;
}

const sampleUser = UserProfile(
  fullName: 'Alex Morgan',
  email: 'alex.morgan@email.com',
  nationality: 'Australia',
  passportId: 'P1234567',
);

const List<String> sampleCountries = [
  'Indonesia',
  'Australia',
  'Singapore',
  'United Kingdom',
  'United States',
  'Japan',
  'Germany',
  'France',
  'Other',
];
