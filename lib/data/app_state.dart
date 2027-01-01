import 'package:flutter/foundation.dart';

import 'admin_data.dart';
import 'places.dart';
import 'tickets.dart';

class AppState extends ChangeNotifier {
  AppState._();
  static final AppState instance = AppState._();

  // Language preference (ID / EN)
  String language = 'EN';

  // Current Tourist profile (Screen 12 · My Profile)
  String fullName = 'Alex Morgan';
  String email = 'alex.morgan@email.com';
  String nationality = 'Australia';
  String idPassport = 'P1234567';

  // Bookmarked destinations
  final Set<String> bookmarkedPlaceIds = {'kelingking'};

  // Booking flow draft (Screens 06 -> 07 -> 08 -> 09)
  final BookingDraft booking = BookingDraft(
    visitDate: DateTime(2026, 11, 24),
  );

  // Active & past tickets (Screens 10 & 11)
  // Active passes start empty until the tourist completes a booking (UC-05–UC-07).
  final List<RetributionTicket> tickets = [
    const RetributionTicket(
      id: 'NP-261112-0318',
      visitDateLabel: '12 Nov 2026',
      shortDateLabel: '12 Nov',
      fullDateLabel: 'Thu, 12 November 2026',
      leadVisitor: 'Alex Morgan',
      nationality: 'Australia',
      category: VisitorCategory.foreign,
      adults: 2,
      children: 1,
      totalPaid: 67000,
      paymentMethod: 'QRIS',
      status: TicketStatus.used,
      checkedInAt: 'Banjar Nyuh Port · 09:41 WITA',
      verifiedBy: 'Officer Wayan',
    ),
    const RetributionTicket(
      id: 'NP-261108-0221',
      visitDateLabel: '08 Nov 2026',
      shortDateLabel: '08 Nov',
      fullDateLabel: 'Sun, 08 November 2026',
      leadVisitor: 'Alex Morgan',
      nationality: 'Indonesia',
      category: VisitorCategory.domestic,
      adults: 2,
      children: 0,
      totalPaid: 32000,
      paymentMethod: 'Virtual Account',
      status: TicketStatus.used,
      checkedInAt: 'Banjar Nyuh Port · 08:25 WITA',
      verifiedBy: 'Officer Wayan',
    ),
    const RetributionTicket(
      id: 'NP-261021-0117',
      visitDateLabel: '21 Oct 2026',
      shortDateLabel: '21 Oct',
      fullDateLabel: 'Wed, 21 October 2026',
      leadVisitor: 'Alex Morgan',
      nationality: 'Australia',
      category: VisitorCategory.foreign,
      adults: 1,
      children: 0,
      totalPaid: 27000,
      paymentMethod: 'Credit / Debit Card',
      status: TicketStatus.refunded,
      checkedInAt: 'Refund processed via Dinas Pariwisata',
      verifiedBy: 'Admin Portal',
    ),
  ];

  // Field Officer state (synced from FastAPI on startup)
  int officerCheckedInCount = 0;
  int officerUsedCount = 6;
  int officerInvalidCount = 2;

  final List<ScanLogEntry> scanLogs = [
    const ScanLogEntry(
      visitorName: 'Alex Morgan',
      ticketId: 'NP-261124-0842',
      subtitle: 'NP-261124-0842 · 3 visitors',
      timeWita: '09:41',
      status: ScanStatus.valid,
      categoryLabel: 'Foreign',
      groupSizeLabel: '2 Adults, 1 Child',
    ),
    const ScanLogEntry(
      visitorName: 'Sofia Tan',
      ticketId: 'NP-261124-0731',
      subtitle: 'NP-261124-0731 · 2 visitors',
      timeWita: '09:40',
      status: ScanStatus.used,
      categoryLabel: 'Domestic',
      groupSizeLabel: '2 Adults',
    ),
    const ScanLogEntry(
      visitorName: 'Unknown Ticket',
      ticketId: 'NP-261124-0999',
      subtitle: 'NP-261124-0999 · Not found',
      timeWita: '09:38',
      status: ScanStatus.invalid,
      categoryLabel: 'Unknown',
      groupSizeLabel: '—',
    ),
    const ScanLogEntry(
      visitorName: 'Made Arya',
      ticketId: 'NP-261124-0688',
      subtitle: 'NP-261124-0688 · 4 visitors',
      timeWita: '09:36',
      status: ScanStatus.valid,
      categoryLabel: 'Domestic',
      groupSizeLabel: '4 Adults',
    ),
    const ScanLogEntry(
      visitorName: 'Emma Wilson',
      ticketId: 'NP-261124-0612',
      subtitle: 'NP-261124-0612 · 2 visitors',
      timeWita: '09:32',
      status: ScanStatus.valid,
      categoryLabel: 'Foreign',
      groupSizeLabel: '2 Adults',
    ),
  ];

  RetributionTicket? lastConfirmedTicket;

  // Admin state (UC-16 to UC-24)
  String lastRateUpdated = 'OGOD Policy · Jul 2026';

  final List<DestinationPlace> managedDestinations = List<DestinationPlace>.from(
    kDestinations,
  );

  final List<HistoricalUploadRecord> uploadedDatasets = [
    const HistoricalUploadRecord(
      fileName: 'klungkung_nusa_penida_2025_2026.csv',
      uploadedAt: '27 Dec 2026 · Official Klungkung Data',
      rowCount: 24,
      dateRange: 'Jan 2025 – Dec 2026 (3.09M visits · Rp 78.5B)',
    ),
  ];

  int forecastHorizonMonths = 6;
  bool forecastUseSeasonal = true;
  bool forecastFreshlyRun = false;
  double forecastMae = 47372;
  double forecastRmse = 51491;
  double forecastMape = 45.7;
  int avgRevenuePerVisitorIdr = 25380;

  /// Exact 2027 projections from OLS Linear Regression on official 2025-2026 data:
  /// - predictedVisitors = Seasonal Linear Regression (OLS trend + monthly index)
  /// - baselineVisitors  = Pure OLS Linear Regression (y = 37,768.1 + 7,294.4 * t)
  final List<ForecastPoint> forecastSeries = [
    const ForecastPoint(
      month: 'Jan',
      predictedVisitors: 241576,
      baselineVisitors: 220127,
      season: SeasonLevel.low,
    ),
    const ForecastPoint(
      month: 'Feb',
      predictedVisitors: 188182,
      baselineVisitors: 227422,
      season: SeasonLevel.low,
    ),
    const ForecastPoint(
      month: 'Mar',
      predictedVisitors: 144087,
      baselineVisitors: 234716,
      season: SeasonLevel.low,
    ),
    const ForecastPoint(
      month: 'Apr',
      predictedVisitors: 245159,
      baselineVisitors: 242011,
      season: SeasonLevel.mid,
    ),
    const ForecastPoint(
      month: 'May',
      predictedVisitors: 263418,
      baselineVisitors: 249305,
      season: SeasonLevel.mid,
    ),
    const ForecastPoint(
      month: 'Jun',
      predictedVisitors: 244302,
      baselineVisitors: 256599,
      season: SeasonLevel.mid,
    ),
    const ForecastPoint(
      month: 'Jul',
      predictedVisitors: 265912,
      baselineVisitors: 263894,
      season: SeasonLevel.high,
    ),
    const ForecastPoint(
      month: 'Aug',
      predictedVisitors: 277772,
      baselineVisitors: 271188,
      season: SeasonLevel.high,
    ),
    const ForecastPoint(
      month: 'Sep',
      predictedVisitors: 411143,
      baselineVisitors: 278482,
      season: SeasonLevel.high,
    ),
    const ForecastPoint(
      month: 'Oct',
      predictedVisitors: 378296,
      baselineVisitors: 285777,
      season: SeasonLevel.high,
    ),
    const ForecastPoint(
      month: 'Nov',
      predictedVisitors: 252409,
      baselineVisitors: 293071,
      season: SeasonLevel.mid,
    ),
    const ForecastPoint(
      month: 'Dec',
      predictedVisitors: 224143,
      baselineVisitors: 300366,
      season: SeasonLevel.low,
    ),
  ];

  final List<ManagedUser> managedUsers = [
    const ManagedUser(
      id: 'USR-001',
      name: 'I Putu Erlang Erdiana',
      email: 'admin@klungkungkab.go.id',
      role: UserRole.admin,
      locationOrOrigin: 'Dinas Pariwisata Klungkung',
    ),
    const ManagedUser(
      id: 'USR-002',
      name: 'Officer Wayan Sudiarta',
      email: 'wayan@klungkungkab.go.id',
      role: UserRole.officer,
      locationOrOrigin: 'Toya Pakeh Harbor',
    ),
    const ManagedUser(
      id: 'USR-003',
      name: 'Officer Kadek Mahendra',
      email: 'kadek.officer@klungkungkab.go.id',
      role: UserRole.officer,
      locationOrOrigin: 'Banjar Nyuh Harbor',
    ),
    const ManagedUser(
      id: 'USR-004',
      name: 'Alex Morgan',
      email: 'alex.morgan@email.com',
      role: UserRole.tourist,
      locationOrOrigin: 'Australia',
    ),
    const ManagedUser(
      id: 'USR-005',
      name: 'Sofia Tan',
      email: 'sofia.tan@email.com',
      role: UserRole.tourist,
      locationOrOrigin: 'Indonesia',
    ),
  ];

  void updateRetributionRates({
    required int domesticAdult,
    required int domesticChild,
    required int foreignAdult,
    required int foreignChild,
    required int serviceFee,
  }) {
    RetributionRates.domesticAdult = domesticAdult;
    RetributionRates.domesticChild = domesticChild;
    RetributionRates.foreignAdult = foreignAdult;
    RetributionRates.foreignChild = foreignChild;
    RetributionRates.serviceFee = serviceFee;
    lastRateUpdated = 'Updated just now · Admin Portal';
    notifyListeners();
  }

  void addDestination(DestinationPlace place) {
    managedDestinations.insert(0, place);
    notifyListeners();
  }

  void removeDestination(String id) {
    managedDestinations.removeWhere((p) => p.id == id);
    notifyListeners();
  }

  void uploadHistoricalDataset(String fileName, int rowCount, String range) {
    uploadedDatasets.insert(
      0,
      HistoricalUploadRecord(
        fileName: fileName,
        uploadedAt: 'Just now · Admin Portal',
        rowCount: rowCount,
        dateRange: range,
      ),
    );
    notifyListeners();
  }

  void runLinearForecast(int horizonMonths, {bool seasonal = true}) {
    forecastHorizonMonths = horizonMonths;
    forecastUseSeasonal = seasonal;
    forecastFreshlyRun = true;
    forecastMae = seasonal ? 47372 : 51419;
    forecastRmse = seasonal ? 51491 : 67620;
    forecastMape = seasonal ? 45.7 : 52.2;
    notifyListeners();
  }

  void processRefund(String ticketId) {
    final i = tickets.indexWhere((t) => t.id == ticketId);
    if (i == -1) return;
    tickets[i] = tickets[i].copyWith(
      status: TicketStatus.refunded,
      checkedInAt: 'Refund processed via Admin Portal',
      verifiedBy: 'Admin Portal',
    );
    notifyListeners();
  }

  void addManagedUser(ManagedUser user) {
    managedUsers.insert(0, user);
    notifyListeners();
  }

  void updateUserRole(String userId, UserRole role) {
    final i = managedUsers.indexWhere((u) => u.id == userId);
    if (i == -1) return;
    managedUsers[i] = managedUsers[i].copyWith(role: role);
    notifyListeners();
  }

  void toggleUserActive(String userId) {
    final i = managedUsers.indexWhere((u) => u.id == userId);
    if (i == -1) return;
    managedUsers[i] = managedUsers[i].copyWith(active: !managedUsers[i].active);
    notifyListeners();
  }

  String get initials {
    final parts = fullName.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return 'NP';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  List<RetributionTicket> get activeTickets =>
      tickets.where((t) => t.status == TicketStatus.valid).toList();

  List<RetributionTicket> get pastTickets =>
      tickets.where((t) => t.status != TicketStatus.valid).toList();

  void setLanguage(String code) {
    if (language == code) return;
    language = code;
    notifyListeners();
  }

  void toggleBookmark(String placeId) {
    if (!bookmarkedPlaceIds.add(placeId)) {
      bookmarkedPlaceIds.remove(placeId);
    }
    notifyListeners();
  }

  void updateProfile({
    String? name,
    String? mail,
    String? country,
    String? passport,
  }) {
    if (name != null) fullName = name;
    if (mail != null) email = mail;
    if (country != null) nationality = country;
    if (passport != null) idPassport = passport;
    notifyListeners();
  }

  void updateBooking(VoidCallback mutate) {
    mutate();
    notifyListeners();
  }

  RetributionTicket confirmPayment() {
    final d = booking.visitDate;
    final yy = (d.year % 100).toString().padLeft(2, '0');
    final mm = d.month.toString().padLeft(2, '0');
    final dd = d.day.toString().padLeft(2, '0');
    final seq = (843 + tickets.length).toString().padLeft(4, '0');
    final id = 'NP-$yy$mm$dd-$seq';
    return recordMidtransPaidTicket(
      ticketCode: id,
      totalPaid: booking.grandTotal,
      paymentMethod: booking.paymentMethod.contains('QRIS')
          ? 'QRIS · Midtrans'
          : '${booking.paymentMethod} · Midtrans',
    );
  }

  RetributionTicket recordMidtransPaidTicket({
    required String ticketCode,
    required int totalPaid,
    required String paymentMethod,
  }) {
    final d = booking.visitDate;
    final existingIdx = tickets.indexWhere((t) => t.id == ticketCode);
    final ticket = RetributionTicket(
      id: ticketCode,
      visitDateLabel: _formatWeekdayShort(d),
      shortDateLabel: _formatDayMonth(d),
      fullDateLabel: _formatFullDate(d),
      leadVisitor: booking.leadName.isEmpty ? fullName : booking.leadName,
      nationality: booking.nationality,
      category: booking.category,
      adults: booking.adults,
      children: booking.children,
      totalPaid: totalPaid,
      paymentMethod: paymentMethod,
      status: TicketStatus.valid,
    );
    if (existingIdx != -1) {
      tickets[existingIdx] = ticket;
    } else {
      tickets.insert(0, ticket);
    }
    lastConfirmedTicket = ticket;
    notifyListeners();
    return ticket;
  }

  void toggleOfflineSaved(String ticketId) {
    final i = tickets.indexWhere((t) => t.id == ticketId);
    if (i == -1) return;
    tickets[i] = tickets[i].copyWith(savedOffline: !tickets[i].savedOffline);
    notifyListeners();
  }

  /// Validates a ticket ID for the Officer Scanner (Screens 14–17).
  ScanValidationResult validateTicketId(String rawInput) {
    final code = rawInput.trim().toUpperCase();
    if (code == 'NP-261124-0731' || code.endsWith('0731')) {
      officerUsedCount += 1;
      const entry = ScanLogEntry(
        visitorName: 'Sofia Tan',
        ticketId: 'NP-261124-0731',
        subtitle: 'NP-261124-0731 · 2 visitors',
        timeWita: '09:42',
        status: ScanStatus.used,
        categoryLabel: 'Domestic',
        groupSizeLabel: '2 Adults',
      );
      scanLogs.insert(0, entry);
      notifyListeners();
      return const ScanValidationResult(
        status: ScanStatus.used,
        ticketId: 'NP-261124-0731',
        visitorLabel: 'Sofia Tan · Domestic',
        groupSize: '2 Adults',
        timestampLabel: 'Today at 09:18 WITA',
      );
    }

    final match = tickets.where((t) => t.id.toUpperCase() == code).toList();
    if (match.isNotEmpty) {
      final t = match.first;
      if (t.status == TicketStatus.used) {
        officerUsedCount += 1;
        notifyListeners();
        return ScanValidationResult(
          status: ScanStatus.used,
          ticketId: t.id,
          visitorLabel: '${t.leadVisitor} · ${t.categoryLabel}',
          groupSize: t.compactVisitors,
          timestampLabel: t.checkedInAt ?? 'Today at 09:18 WITA',
        );
      }
      if (t.status == TicketStatus.valid) {
        officerCheckedInCount += t.totalVisitors;
        final group =
            '${t.adults} Adult${t.adults > 1 ? 's' : ''}${t.children > 0 ? ', ${t.children} Child${t.children > 1 ? 'ren' : ''}' : ''}';
        scanLogs.insert(
          0,
          ScanLogEntry(
            visitorName: t.leadVisitor,
            ticketId: t.id,
            subtitle: '${t.id} · ${t.totalVisitors} visitors',
            timeWita: '09:41',
            status: ScanStatus.valid,
            categoryLabel: t.categoryLabel,
            groupSizeLabel: group,
          ),
        );
        notifyListeners();
        return ScanValidationResult(
          status: ScanStatus.valid,
          ticketId: t.id,
          visitorLabel: '${t.leadVisitor} · ${t.categoryLabel}',
          groupSize: group,
          timestampLabel: '24 Nov 2026 · 09:41 WITA',
          visitorCount: t.totalVisitors,
        );
      }
    }

    officerInvalidCount += 1;
    final cleanId = code.isEmpty ? 'NP-261124-0999' : code;
    scanLogs.insert(
      0,
      ScanLogEntry(
        visitorName: 'Unknown Ticket',
        ticketId: cleanId,
        subtitle: '$cleanId · Not found',
        timeWita: '09:42',
        status: ScanStatus.invalid,
        categoryLabel: 'Unknown',
        groupSizeLabel: '—',
      ),
    );
    notifyListeners();
    return ScanValidationResult(
      status: ScanStatus.invalid,
      ticketId: cleanId,
      visitorLabel: 'Not found in server',
      groupSize: 'Hold visitor at checkpoint',
      timestampLabel: 'Toya Pakeh Harbor',
    );
  }

  /// Mirror a live FastAPI QR validation outcome into local AppState so
  /// Tourist Tickets and Officer Activity tabs stay in sync immediately.
  void syncServerValidationResult({
    required String ticketCode,
    required ScanStatus status,
    required String visitorName,
    required String categoryLabel,
    required String groupSizeLabel,
    required String timeWita,
    int visitorCount = 1,
  }) {
    if (status == ScanStatus.valid) {
      officerCheckedInCount += visitorCount > 0 ? visitorCount : 1;
      for (var i = 0; i < tickets.length; i++) {
        if (tickets[i].id.toUpperCase() == ticketCode.toUpperCase()) {
          tickets[i] = tickets[i].copyWith(
            status: TicketStatus.used,
            checkedInAt: '$timeWita WITA',
            verifiedBy: 'Officer Wayan',
          );
          break;
        }
      }
    } else if (status == ScanStatus.used) {
      officerUsedCount += 1;
    } else {
      officerInvalidCount += 1;
    }

    scanLogs.insert(
      0,
      ScanLogEntry(
        visitorName: visitorName,
        ticketId: ticketCode,
        subtitle: '$ticketCode · $groupSizeLabel',
        timeWita: timeWita,
        status: status,
        categoryLabel: categoryLabel,
        groupSizeLabel: groupSizeLabel,
      ),
    );
    notifyListeners();
  }

  /// Sync live shift KPIs and logs fetched from GET /api/officer/scan-logs.
  void applyServerScanSummary({
    required int checkedInCount,
    required int alreadyUsedCount,
    required int invalidCount,
    required List<ScanLogEntry> logs,
  }) {
    officerCheckedInCount = checkedInCount;
    officerUsedCount = alreadyUsedCount;
    officerInvalidCount = invalidCount;
    scanLogs
      ..clear()
      ..addAll(logs);
    notifyListeners();
  }

  /// Sync a single ticket's live status from GET /api/tickets/{ticket_code}.
  void applyServerTicketStatus({
    required String ticketCode,
    required TicketStatus status,
    String? note,
  }) {
    for (var i = 0; i < tickets.length; i++) {
      if (tickets[i].id.toUpperCase() == ticketCode.toUpperCase()) {
        if (tickets[i].status != status) {
          tickets[i] = tickets[i].copyWith(
            status: status,
            checkedInAt: status == TicketStatus.used ? (note ?? 'Checked in') : null,
            verifiedBy: status == TicketStatus.used ? 'Officer Wayan' : null,
          );
          notifyListeners();
        }
        break;
      }
    }
  }

  static const _weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  static const _monthsShort = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec'
  ];
  static const _monthsFull = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December'
  ];

  static String formatWeekdayShort(DateTime d) => _formatWeekdayShort(d);
  static String _formatWeekdayShort(DateTime d) =>
      '${_weekdays[d.weekday - 1]}, ${d.day} ${_monthsShort[d.month - 1]} ${d.year}';
  static String _formatDayMonth(DateTime d) =>
      '${d.day} ${_monthsShort[d.month - 1]}';
  static String _formatFullDate(DateTime d) =>
      '${_weekdays[d.weekday - 1]}, ${d.day} ${_monthsFull[d.month - 1]} ${d.year}';
}

class ScanValidationResult {
  const ScanValidationResult({
    required this.status,
    required this.ticketId,
    required this.visitorLabel,
    required this.groupSize,
    required this.timestampLabel,
    this.visitorCount = 3,
  });

  final ScanStatus status;
  final String ticketId;
  final String visitorLabel;
  final String groupSize;
  final String timestampLabel;
  final int visitorCount;
}
