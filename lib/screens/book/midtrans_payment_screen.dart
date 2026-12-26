import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../app/theme.dart';
import '../../components/app_icon.dart';
import '../../components/primary_button.dart';
import '../../data/app_state.dart';
import '../../services/payment_service.dart';

/// Midtrans Snap Checkout Screen (UC-13) hosting the Snap redirect URL in a WebView
/// with live status polling and server-verified settlement reconciliation.
class MidtransPaymentScreen extends StatefulWidget {
  const MidtransPaymentScreen({super.key, required this.session});

  final MidtransCheckoutSession session;

  @override
  State<MidtransPaymentScreen> createState() => _MidtransPaymentScreenState();
}

class _MidtransPaymentScreenState extends State<MidtransPaymentScreen> {
  late final WebViewController _controller;
  bool _loadingPage = true;
  bool _checkingStatus = false;
  bool _navigated = false;
  String? _statusMessage;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(AppColors.alabaster)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (_) {
            if (mounted) setState(() => _loadingPage = true);
          },
          onPageFinished: (url) {
            if (mounted) setState(() => _loadingPage = false);
            _handleCallbackUrlIfMatched(url);
          },
          onNavigationRequest: (request) {
            if (_isCallbackUrl(request.url)) {
              _handleCallbackUrlIfMatched(request.url);
            }
            return NavigationDecision.navigate;
          },
        ),
      )
      ..loadRequest(Uri.parse(widget.session.redirectUrl));
  }

  bool _isCallbackUrl(String url) {
    final lower = url.toLowerCase();
    return lower.contains('/api/payments/callback/finish') ||
        lower.contains('transaction_status=settlement') ||
        lower.contains('transaction_status=capture') ||
        lower.contains('transaction_status=cancel') ||
        lower.contains('transaction_status=expire');
  }

  Future<void> _handleCallbackUrlIfMatched(String url) async {
    if (!_isCallbackUrl(url) || _navigated) return;
    await _verifyStatus(silentPending: false);
  }

  Future<void> _verifyStatus({bool silentPending = false}) async {
    if (_checkingStatus || _navigated) return;
    setState(() {
      _checkingStatus = true;
      _statusMessage = null;
    });

    try {
      final status = await PaymentService.instance
          .fetchPaymentStatus(widget.session.orderId);
      if (!mounted) return;

      if (status.isPaid) {
        _navigated = true;
        final methodLabel = status.paymentType != null &&
                status.paymentType!.trim().isNotEmpty
            ? '${status.paymentType!.toUpperCase()} · Midtrans'
            : '${status.paymentMethod} · Midtrans';
        AppState.instance.recordMidtransPaidTicket(
          ticketCode: status.ticketCode,
          totalPaid: status.grossAmount,
          paymentMethod: methodLabel,
        );
        context.go('/book/confirmed');
        return;
      }

      if (status.isFailed) {
        setState(() {
          _statusMessage =
              'Payment was ${status.midtransStatus}. You can go back and try again.';
        });
        return;
      }

      if (!silentPending) {
        setState(() {
          _statusMessage =
              'Payment is still pending. Complete payment above, then tap Check Status.';
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _statusMessage = e.toString());
    } finally {
      if (mounted) setState(() => _checkingStatus = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.session;
    final modeBadge = s.mode == 'production'
        ? 'MIDTRANS LIVE'
        : s.mode == 'sandbox'
            ? 'MIDTRANS SANDBOX'
            : 'SANDBOX SIMULATOR';

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
      ),
      child: Scaffold(
        backgroundColor: AppColors.inkAbyss,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(Sp.xl, 10, Sp.xl, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        GestureDetector(
                          onTap: () => context.pop(),
                          behavior: HitTestBehavior.opaque,
                          child: const Padding(
                            padding: EdgeInsets.all(4),
                            child: AppSvgIcon(
                              'arrow_back',
                              size: 20,
                              color: AppColors.heroText,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Complete Payment',
                                style: AppText.display(
                                  18,
                                  color: AppColors.white,
                                ),
                              ),
                              Text(
                                '${s.ticketCode} · ${formatIdr(s.grossAmount)}',
                                style: AppText.body(
                                  11,
                                  color: AppColors.heroMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 9, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.harborSlate,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: AppColors.harborBorder),
                          ),
                          child: Text(
                            modeBadge,
                            style: AppText.body(
                              9.5,
                              color: AppColors.heroTint,
                              weight: FontWeight.w700,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // WebView Container inside Rounded Sheet
            Expanded(
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(AppTheme.radiusSheet),
                ),
                child: Container(
                  color: AppColors.alabaster,
                  child: Stack(
                    children: [
                      WebViewWidget(controller: _controller),
                      if (_loadingPage)
                        const LinearProgressIndicator(
                          minHeight: 3,
                          color: AppColors.marineSlate,
                          backgroundColor: AppColors.softCoastalTint,
                        ),
                    ],
                  ),
                ),
              ),
            ),

            // Bottom Verification Bar
            Container(
              color: AppColors.white,
              padding: const EdgeInsets.fromLTRB(Sp.xl, 12, Sp.xl, 12),
              child: SafeArea(
                top: false,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (_statusMessage != null) ...[
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 9),
                        margin: const EdgeInsets.only(bottom: 10),
                        decoration: BoxDecoration(
                          color: AppColors.warningBg,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          _statusMessage!,
                          style: AppText.body(
                            11.5,
                            color: AppColors.warning,
                            weight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                    PrimaryButton(
                      text: _checkingStatus
                          ? 'Checking Midtrans Status...'
                          : 'Check Payment Status',
                      height: 46,
                      showChevron: false,
                      leadingSvgIcon: 'shield_valid',
                      onPressed: _checkingStatus ? null : () => _verifyStatus(),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
