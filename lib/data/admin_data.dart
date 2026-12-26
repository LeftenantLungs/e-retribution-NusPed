enum SeasonLevel { low, mid, high }

class ForecastPoint {
  const ForecastPoint({
    required this.month,
    required this.predictedVisitors,
    required this.baselineVisitors,
    required this.season,
  });

  final String month;
  final int predictedVisitors;
  final int baselineVisitors;
  final SeasonLevel season;
}

class HistoricalUploadRecord {
  const HistoricalUploadRecord({
    required this.fileName,
    required this.uploadedAt,
    required this.rowCount,
    required this.dateRange,
  });

  final String fileName;
  final String uploadedAt;
  final int rowCount;
  final String dateRange;
}

enum UserRole { admin, officer, tourist }

class ManagedUser {
  const ManagedUser({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    required this.locationOrOrigin,
    this.active = true,
  });

  final String id;
  final String name;
  final String email;
  final UserRole role;
  final String locationOrOrigin;
  final bool active;

  String get roleLabel => switch (role) {
        UserRole.admin => 'Admin',
        UserRole.officer => 'Field Officer',
        UserRole.tourist => 'Tourist',
      };

  ManagedUser copyWith({
    UserRole? role,
    bool? active,
  }) =>
      ManagedUser(
        id: id,
        name: name,
        email: email,
        role: role ?? this.role,
        locationOrOrigin: locationOrOrigin,
        active: active ?? this.active,
      );
}
