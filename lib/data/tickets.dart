enum TicketStatus {
  valid('Valid'),
  used('Used'),
  refunded('Refunded');

  const TicketStatus(this.label);
  final String label;
}

class Ticket {
  const Ticket({
    required this.id,
    required this.visitDate,
    required this.holderName,
    required this.category,
    required this.adults,
    required this.children,
    required this.totalIdr,
    required this.status,
  });

  final String id;
  final String visitDate;
  final String holderName;
  final String category;
  final int adults;
  final int children;
  final int totalIdr;
  final TicketStatus status;

  int get totalVisitors => adults + children;

  String get visitorsLabel =>
      '$totalVisitors ${totalVisitors == 1 ? 'visitor' : 'visitors'}';

  String get breakdownLabel {
    final adultText = '$adults ${adults == 1 ? 'adult' : 'adults'}';
    if (children == 0) return adultText;
    final childText = '$children ${children == 1 ? 'child' : 'children'}';
    return '$adultText, $childText';
  }

  String get formattedAmount {
    final s = totalIdr.toString();
    final buf = StringBuffer();
    for (var i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) buf.write(',');
      buf.write(s[i]);
    }
    return 'IDR $buf';
  }
}

const List<Ticket> activeTickets = [
  Ticket(
    id: 'NP-261124-0842',
    visitDate: '24 Nov 2026',
    holderName: 'Alex Morgan',
    category: 'Foreign',
    adults: 2,
    children: 1,
    totalIdr: 67000,
    status: TicketStatus.valid,
  ),
];

const List<Ticket> pastTickets = [
  Ticket(
    id: 'NP-261112-0318',
    visitDate: '12 Nov 2026',
    holderName: 'Alex Morgan',
    category: 'Foreign',
    adults: 2,
    children: 1,
    totalIdr: 67000,
    status: TicketStatus.used,
  ),
  Ticket(
    id: 'NP-261108-0221',
    visitDate: '08 Nov 2026',
    holderName: 'Alex Morgan',
    category: 'Domestic',
    adults: 2,
    children: 0,
    totalIdr: 32000,
    status: TicketStatus.used,
  ),
  Ticket(
    id: 'NP-261021-0117',
    visitDate: '21 Oct 2026',
    holderName: 'Alex Morgan',
    category: 'Foreign',
    adults: 1,
    children: 0,
    totalIdr: 27000,
    status: TicketStatus.refunded,
  ),
];
