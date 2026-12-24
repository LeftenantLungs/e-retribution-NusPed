enum VisitorCategory { domestic, foreign }

enum TicketStatus { valid, used, refunded }

enum ScanStatus { valid, used, invalid }

class RetributionRates {
  RetributionRates._();

  static const int domesticAdult = 15000;
  static const int domesticChild = 10000;
  static const int foreignAdult = 25000;
  static const int foreignChild = 15000;
  static const int serviceFee = 2000;

  static int adultPrice(VisitorCategory category) =>
      category == VisitorCategory.domestic ? domesticAdult : foreignAdult;

  static int childPrice(VisitorCategory category) =>
      category == VisitorCategory.domestic ? domesticChild : foreignChild;
}

class BookingDraft {
  BookingDraft({
    required this.visitDate,
    this.category = VisitorCategory.foreign,
    this.adults = 2,
    this.children = 1,
    this.leadName = 'Alex Morgan',
    this.email = 'alex.morgan@email.com',
    this.nationality = 'Australia',
    this.idPassport = 'P1234567',
    this.paymentMethod = 'QRIS (Instant)',
  });

  DateTime visitDate;
  VisitorCategory category;
  int adults;
  int children;
  String leadName;
  String email;
  String nationality;
  String idPassport;
  String paymentMethod;

  int get totalVisitors => adults + children;
  int get adultSubtotal => adults * RetributionRates.adultPrice(category);
  int get childSubtotal => children * RetributionRates.childPrice(category);
  int get subtotal => adultSubtotal + childSubtotal;
  int get grandTotal => subtotal + RetributionRates.serviceFee;

  String get categoryLabel =>
      category == VisitorCategory.domestic ? 'Domestic' : 'Foreign';

  String get visitorBreakdown {
    final parts = <String>[];
    if (adults > 0) parts.add('$adults Adult${adults > 1 ? 's' : ''}');
    if (children > 0) parts.add('$children Child${children > 1 ? 'ren' : ''}');
    return parts.isEmpty ? '0 Visitors' : parts.join(', ');
  }

  String get compactBreakdown => '${adults}A · ${children}C';
}

class RetributionTicket {
  const RetributionTicket({
    required this.id,
    required this.visitDateLabel,
    required this.shortDateLabel,
    required this.fullDateLabel,
    required this.leadVisitor,
    required this.nationality,
    required this.category,
    required this.adults,
    required this.children,
    required this.totalPaid,
    required this.paymentMethod,
    required this.status,
    this.checkedInAt,
    this.verifiedBy,
    this.savedOffline = false,
  });

  final String id;
  final String visitDateLabel;
  final String shortDateLabel;
  final String fullDateLabel;
  final String leadVisitor;
  final String nationality;
  final VisitorCategory category;
  final int adults;
  final int children;
  final int totalPaid;
  final String paymentMethod;
  final TicketStatus status;
  final String? checkedInAt;
  final String? verifiedBy;
  final bool savedOffline;

  int get totalVisitors => adults + children;

  String get categoryLabel =>
      category == VisitorCategory.domestic ? 'Domestic' : 'Foreign';

  String get visitorSummary {
    final parts = <String>[];
    if (adults > 0) parts.add('$adults Adult${adults > 1 ? 's' : ''}');
    if (children > 0) parts.add('$children Child${children > 1 ? 'ren' : ''}');
    return '$totalVisitors visitor${totalVisitors > 1 ? 's' : ''} · $categoryLabel (${parts.join(', ')})';
  }

  String get compactVisitors => '${adults}A · ${children}C';

  RetributionTicket copyWith({
    TicketStatus? status,
    String? checkedInAt,
    String? verifiedBy,
    bool? savedOffline,
  }) =>
      RetributionTicket(
        id: id,
        visitDateLabel: visitDateLabel,
        shortDateLabel: shortDateLabel,
        fullDateLabel: fullDateLabel,
        leadVisitor: leadVisitor,
        nationality: nationality,
        category: category,
        adults: adults,
        children: children,
        totalPaid: totalPaid,
        paymentMethod: paymentMethod,
        status: status ?? this.status,
        checkedInAt: checkedInAt ?? this.checkedInAt,
        verifiedBy: verifiedBy ?? this.verifiedBy,
        savedOffline: savedOffline ?? this.savedOffline,
      );
}

class ScanLogEntry {
  const ScanLogEntry({
    required this.visitorName,
    required this.ticketId,
    required this.subtitle,
    required this.timeWita,
    required this.status,
    required this.categoryLabel,
    required this.groupSizeLabel,
  });

  final String visitorName;
  final String ticketId;
  final String subtitle;
  final String timeWita;
  final ScanStatus status;
  final String categoryLabel;
  final String groupSizeLabel;
}
