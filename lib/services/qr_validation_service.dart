import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

import '../data/app_state.dart';
import '../data/tickets.dart';
import 'payment_service.dart';

class OfficerScanSummary {
  const OfficerScanSummary({
    required this.checkedInCount,
    required this.alreadyUsedCount,
    required this.invalidCount,
    required this.totalScans,
    required this.logs,
    required this.fromServer,
  });

  final int checkedInCount;
  final int alreadyUsedCount;
  final int invalidCount;
  final int totalScans;
  final List<ScanLogEntry> logs;
  final bool fromServer;
}

/// HTTP & offline storage client for UC-09, UC-10, UC-12, UC-13, UC-14, UC-15, UC-16.
class QrValidationService {
  QrValidationService._();
  static final QrValidationService instance = QrValidationService._();

  String get _baseUrl => PaymentService.instance.baseUrl;

  ScanStatus _parseStatus(String raw) {
    return switch (raw.toLowerCase()) {
      'valid' => ScanStatus.valid,
      'used' => ScanStatus.used,
      _ => ScanStatus.invalid,
    };
  }

  /// UC-12, UC-13, UC-14: Validate QR payload or manual ticket ID against FastAPI.
  /// Falls back cleanly to local AppState if the FastAPI server is offline.
  Future<({ScanValidationResult result, bool fromServer})> validateTicket({
    required String ticketCode,
    String method = 'qr_camera',
    String officerName = 'Officer Wayan',
    String checkpoint = 'Banjar Nyuh Port',
  }) async {
    final normalized = ticketCode.trim().toUpperCase();
    try {
      final resp = await http
          .post(
            Uri.parse('$_baseUrl/api/officer/validate'),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode({
              'ticket_code': normalized,
              'method': method,
              'officer_name': officerName,
              'checkpoint': checkpoint,
            }),
          )
          .timeout(const Duration(seconds: 6));

      if (resp.statusCode == 200) {
        final data = jsonDecode(resp.body) as Map<String, dynamic>;
        final status = _parseStatus((data['status'] ?? 'invalid') as String);
        final res = ScanValidationResult(
          status: status,
          ticketId: (data['ticket_code'] ?? normalized) as String,
          visitorLabel: (data['visitor_label'] ?? 'Not in system') as String,
          groupSize: (data['group_size'] ?? 'Entry denied') as String,
          visitorCount: (data['visitor_count'] ?? 0) as int,
          timestampLabel: (data['timestamp_label'] ?? checkpoint) as String,
        );

        // Mirror server result into AppState so Tourist & Officer Activity tabs stay in sync
        final logJson = data['log'] as Map<String, dynamic>?;
        AppState.instance.syncServerValidationResult(
          ticketCode: res.ticketId,
          status: status,
          visitorName: (logJson?['visitor_name'] ?? res.visitorLabel) as String,
          categoryLabel: (logJson?['category'] ?? '—') as String,
          groupSizeLabel: (logJson?['group_size'] ?? res.groupSize) as String,
          timeWita: (logJson?['time_wita'] ?? 'Just now') as String,
          visitorCount: res.visitorCount,
        );
        return (result: res, fromServer: true);
      }
    } catch (_) {
      // Fall back to local AppState validation when backend is not running.
    }

    final localRes = AppState.instance.validateTicketId(normalized);
    return (result: localRes, fromServer: false);
  }

  /// UC-09: Sync an active ticket's live status from FastAPI so if an Officer
  /// already scanned it, the Tourist tab reflects 'Used' automatically.
  Future<void> syncTicketStatus(String ticketCode) async {
    try {
      final resp = await http
          .get(Uri.parse('$_baseUrl/api/tickets/${Uri.encodeComponent(ticketCode)}'))
          .timeout(const Duration(seconds: 4));
      if (resp.statusCode == 200) {
        final data = jsonDecode(resp.body) as Map<String, dynamic>;
        final rawStatus = (data['status'] ?? 'valid').toString().toLowerCase();
        final status = switch (rawStatus) {
          'used' => TicketStatus.used,
          'refunded' => TicketStatus.refunded,
          _ => TicketStatus.valid,
        };
        AppState.instance.applyServerTicketStatus(
          ticketCode: ticketCode,
          status: status,
          note: data['note'] as String?,
        );
      }
    } catch (_) {
      // Ignore if backend is offline.
    }
  }

  /// UC-15 & UC-16: Fetch live shift scan KPIs & records from FastAPI.
  Future<OfficerScanSummary> fetchScanLogs({
    String status = 'all',
    String query = '',
  }) async {
    try {
      final uri = Uri.parse('$_baseUrl/api/officer/scan-logs').replace(
        queryParameters: {
          'status': status,
          if (query.trim().isNotEmpty) 'q': query.trim(),
        },
      );
      final resp = await http.get(uri).timeout(const Duration(seconds: 5));
      if (resp.statusCode == 200) {
        final data = jsonDecode(resp.body) as Map<String, dynamic>;
        final rawLogs = (data['logs'] as List<dynamic>? ?? []);
        final entries = rawLogs.map((item) {
          final m = item as Map<String, dynamic>;
          final code = (m['ticket_code'] ?? '') as String;
          final note = (m['note'] ?? '') as String;
          final group = (m['group_size'] ?? '—') as String;
          return ScanLogEntry(
            visitorName: (m['visitor_name'] ?? 'Unknown') as String,
            ticketId: code,
            subtitle: note.isNotEmpty ? '$code · $group' : code,
            timeWita: (m['time_wita'] ?? '') as String,
            status: _parseStatus((m['status'] ?? 'invalid') as String),
            categoryLabel: (m['category'] ?? '—') as String,
            groupSizeLabel: group,
          );
        }).toList();

        final summary = OfficerScanSummary(
          checkedInCount: (data['checked_in_count'] ?? 0) as int,
          alreadyUsedCount: (data['already_used_count'] ?? 0) as int,
          invalidCount: (data['invalid_count'] ?? 0) as int,
          totalScans: (data['total_scans'] ?? entries.length) as int,
          logs: entries,
          fromServer: true,
        );
        if (status == 'all' && query.trim().isEmpty) {
          AppState.instance.applyServerScanSummary(
            checkedInCount: summary.checkedInCount,
            alreadyUsedCount: summary.alreadyUsedCount,
            invalidCount: summary.invalidCount,
            logs: summary.logs,
          );
        }
        return summary;
      }
    } catch (_) {
      // Offline fallback to AppState.
    }

    final state = AppState.instance;
    return OfficerScanSummary(
      checkedInCount: state.officerCheckedInCount,
      alreadyUsedCount: state.officerUsedCount,
      invalidCount: state.officerInvalidCount,
      totalScans: state.scanLogs.length,
      logs: List<ScanLogEntry>.from(state.scanLogs),
      fromServer: false,
    );
  }

  /// UC-10: Persist an offline JSON copy of a digital QR pass via path_provider.
  Future<String?> saveOfflinePass(RetributionTicket ticket) async {
    try {
      final dir = await getApplicationDocumentsDirectory();
      final file = File('${dir.path}${Platform.pathSeparator}offline_pass_${ticket.id}.json');
      await file.writeAsString(
        jsonEncode({
          'ticket_id': ticket.id,
          'visit_date': ticket.visitDateLabel,
          'lead_visitor': ticket.leadVisitor,
          'nationality': ticket.nationality,
          'category': ticket.categoryLabel,
          'adults': ticket.adults,
          'children': ticket.children,
          'total_paid_idr': ticket.totalPaid,
          'status': ticket.status.name,
          'saved_at': DateTime.now().toIso8601String(),
        }),
      );
      return file.path;
    } catch (_) {
      return null;
    }
  }

  Future<bool> hasOfflinePass(String ticketId) async {
    try {
      final dir = await getApplicationDocumentsDirectory();
      final file = File(
        '${dir.path}${Platform.pathSeparator}offline_pass_$ticketId.json',
      );
      return await file.exists();
    } catch (_) {
      return false;
    }
  }

  Future<void> removeOfflinePass(String ticketId) async {
    try {
      final dir = await getApplicationDocumentsDirectory();
      final file = File('${dir.path}${Platform.pathSeparator}offline_pass_$ticketId.json');
      if (await file.exists()) {
        await file.delete();
      }
    } catch (_) {
      // Ignore storage deletion errors.
    }
  }
}
