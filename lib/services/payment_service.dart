import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

import '../data/app_state.dart';
import '../data/tickets.dart';

class MidtransCheckoutSession {
  const MidtransCheckoutSession({
    required this.orderId,
    required this.ticketCode,
    required this.grossAmount,
    required this.paymentMethod,
    required this.midtransStatus,
    required this.ticketStatus,
    required this.snapToken,
    required this.redirectUrl,
    required this.mode,
  });

  final String orderId;
  final String ticketCode;
  final int grossAmount;
  final String paymentMethod;
  final String midtransStatus;
  final String ticketStatus;
  final String snapToken;
  final String redirectUrl;
  final String mode;

  factory MidtransCheckoutSession.fromJson(Map<String, dynamic> json) {
    return MidtransCheckoutSession(
      orderId: (json['order_id'] ?? '') as String,
      ticketCode: (json['ticket_code'] ?? '') as String,
      grossAmount: (json['gross_amount'] ?? 0) as int,
      paymentMethod: (json['payment_method'] ?? 'QRIS (Instant)') as String,
      midtransStatus: (json['midtrans_status'] ?? 'pending') as String,
      ticketStatus: (json['ticket_status'] ?? 'pending') as String,
      snapToken: (json['snap_token'] ?? '') as String,
      redirectUrl: (json['redirect_url'] ?? '') as String,
      mode: (json['mode'] ?? 'sandbox') as String,
    );
  }
}

class MidtransPaymentStatus {
  const MidtransPaymentStatus({
    required this.orderId,
    required this.ticketCode,
    required this.grossAmount,
    required this.paymentMethod,
    required this.paymentType,
    required this.midtransStatus,
    required this.ticketStatus,
    required this.mode,
  });

  final String orderId;
  final String ticketCode;
  final int grossAmount;
  final String paymentMethod;
  final String? paymentType;
  final String midtransStatus;
  final String ticketStatus;
  final String mode;

  bool get isPaid =>
      ticketStatus == 'valid' ||
      midtransStatus == 'settlement' ||
      midtransStatus == 'capture';

  bool get isFailed =>
      ticketStatus == 'cancelled' ||
      midtransStatus == 'cancel' ||
      midtransStatus == 'expire' ||
      midtransStatus == 'deny';

  factory MidtransPaymentStatus.fromJson(Map<String, dynamic> json) {
    return MidtransPaymentStatus(
      orderId: (json['order_id'] ?? '') as String,
      ticketCode: (json['ticket_code'] ?? '') as String,
      grossAmount: (json['gross_amount'] ?? 0) as int,
      paymentMethod: (json['payment_method'] ?? 'QRIS') as String,
      paymentType: json['payment_type'] as String?,
      midtransStatus: (json['midtrans_status'] ?? 'pending') as String,
      ticketStatus: (json['ticket_status'] ?? 'pending') as String,
      mode: (json['mode'] ?? 'sandbox') as String,
    );
  }
}

class PaymentApiException implements Exception {
  const PaymentApiException(this.message, {this.isNetworkError = false});

  final String message;
  final bool isNetworkError;

  @override
  String toString() => message;
}

/// HTTP client connecting Flutter Checkout (UC-13) to the FastAPI Midtrans backend.
class PaymentService {
  PaymentService._();
  static final PaymentService instance = PaymentService._();

  static const String _envBaseUrl = String.fromEnvironment('API_BASE_URL');
  String? _overrideBaseUrl;

  void setBaseUrlOverride(String url) {
    final trimmed = url.trim();
    if (trimmed.isEmpty) {
      _overrideBaseUrl = null;
      return;
    }
    final withScheme =
        trimmed.startsWith('http://') || trimmed.startsWith('https://')
            ? trimmed
            : 'http://$trimmed';
    _overrideBaseUrl = withScheme.endsWith('/')
        ? withScheme.substring(0, withScheme.length - 1)
        : withScheme;
  }

  String get baseUrl {
    if (_overrideBaseUrl != null && _overrideBaseUrl!.isNotEmpty) {
      return _overrideBaseUrl!;
    }
    if (_envBaseUrl.isNotEmpty) {
      return _envBaseUrl.endsWith('/')
          ? _envBaseUrl.substring(0, _envBaseUrl.length - 1)
          : _envBaseUrl;
    }
    if (kIsWeb) return 'http://127.0.0.1:8000';
    if (defaultTargetPlatform == TargetPlatform.android) {
      // Android emulator host loopback
      return 'http://10.0.2.2:8000';
    }
    return 'http://127.0.0.1:8000';
  }

  String receiptPdfUrl(String ticketCode) =>
      '$baseUrl/api/tickets/$ticketCode/receipt.pdf';

  Future<MidtransCheckoutSession> createMidtransTransaction(
    BookingDraft draft,
  ) async {
    final uri = Uri.parse('$baseUrl/api/payments/create');
    final body = {
      'visit_date': AppState.formatWeekdayShort(draft.visitDate),
      'category':
          draft.category == VisitorCategory.domestic ? 'domestic' : 'foreign',
      'adults': draft.adults,
      'children': draft.children,
      'lead_visitor':
          draft.leadName.trim().isEmpty ? 'Alex Morgan' : draft.leadName.trim(),
      'email': draft.email.trim().isEmpty
          ? 'alex.morgan@email.com'
          : draft.email.trim(),
      'nationality': draft.nationality.trim().isEmpty
          ? 'Australia'
          : draft.nationality.trim(),
      'id_passport': draft.idPassport.trim(),
      'payment_method': draft.paymentMethod,
    };

    try {
      final res = await http
          .post(
            uri,
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 15));

      if (res.statusCode >= 200 && res.statusCode < 300) {
        return MidtransCheckoutSession.fromJson(
          jsonDecode(res.body) as Map<String, dynamic>,
        );
      }

      String detail = 'Server error (${res.statusCode})';
      try {
        final err = jsonDecode(res.body) as Map<String, dynamic>;
        if (err['detail'] != null) detail = err['detail'].toString();
      } catch (_) {}
      throw PaymentApiException(detail);
    } on PaymentApiException {
      rethrow;
    } catch (e) {
      throw PaymentApiException(
        'Cannot connect to payment server ($baseUrl).',
        isNetworkError: true,
      );
    }
  }

  Future<MidtransPaymentStatus> fetchPaymentStatus(String orderId) async {
    final uri = Uri.parse('$baseUrl/api/payments/$orderId/status');
    try {
      final res = await http.get(uri).timeout(const Duration(seconds: 12));
      if (res.statusCode >= 200 && res.statusCode < 300) {
        return MidtransPaymentStatus.fromJson(
          jsonDecode(res.body) as Map<String, dynamic>,
        );
      }
      throw PaymentApiException(
        'Unable to verify payment status (${res.statusCode}).',
      );
    } on PaymentApiException {
      rethrow;
    } catch (_) {
      throw PaymentApiException(
        'Cannot reach payment server ($baseUrl).',
        isNetworkError: true,
      );
    }
  }

  Future<ReceiptDownloadResult> downloadReceiptPdf(String ticketCode) async {
    final uri = Uri.parse(receiptPdfUrl(ticketCode));
    try {
      final res = await http.get(uri).timeout(const Duration(seconds: 15));
      if (res.statusCode < 200 || res.statusCode >= 300) {
        throw PaymentApiException(
          'Unable to download receipt PDF (${res.statusCode}).',
        );
      }
      final bytes = res.bodyBytes;
      if (bytes.length < 4 ||
          bytes[0] != 0x25 || // %
          bytes[1] != 0x50 || // P
          bytes[2] != 0x44 || // D
          bytes[3] != 0x46) {
        throw const PaymentApiException('Invalid PDF response from server.');
      }

      final fileName = '${ticketCode}_receipt.pdf';
      if (kIsWeb) {
        return ReceiptDownloadResult(
          fileName: fileName,
          savedPath: 'browser memory',
          byteLength: bytes.length,
        );
      }

      Directory targetDir;
      try {
        targetDir = (await getDownloadsDirectory()) ??
            (await getExternalStorageDirectory()) ??
            await getApplicationDocumentsDirectory();
      } catch (_) {
        targetDir = await getApplicationDocumentsDirectory();
      }

      final file = File('${targetDir.path}${Platform.pathSeparator}$fileName');
      await file.writeAsBytes(bytes, flush: true);
      return ReceiptDownloadResult(
        fileName: fileName,
        savedPath: file.path,
        byteLength: bytes.length,
      );
    } on PaymentApiException {
      rethrow;
    } catch (_) {
      throw PaymentApiException(
        'Cannot reach payment server ($baseUrl) to download receipt PDF.',
        isNetworkError: true,
      );
    }
  }
}

class ReceiptDownloadResult {
  const ReceiptDownloadResult({
    required this.fileName,
    required this.savedPath,
    required this.byteLength,
  });

  final String fileName;
  final String savedPath;
  final int byteLength;
}
