import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../app/theme.dart';
import '../../components/app_icon.dart';
import '../../components/primary_button.dart';
import '../../data/app_state.dart';
import '../../data/tickets.dart';
import '../../services/payment_service.dart';
import '../../services/qr_validation_service.dart';

/// Officer Scanner (UC-12), Manual Ticket ID Input (UC-13),
/// and Server-Side Valid / Already Used / Invalid Validation Modals (UC-14).
class OfficerScannerScreen extends StatefulWidget {
  const OfficerScannerScreen({super.key});

  @override
  State<OfficerScannerScreen> createState() => _OfficerScannerScreenState();
}

class _OfficerScannerScreenState extends State<OfficerScannerScreen> {
  final MobileScannerController _scannerController = MobileScannerController(
    facing: CameraFacing.back,
    detectionSpeed: DetectionSpeed.normal,
    autoStart: true,
  );
  final GlobalKey _scannerKey = GlobalKey();
  final TextEditingController _manualIdController = TextEditingController(
    text: 'NP-261124-0842',
  );

  bool _flashOn = false;
  bool _useLiveCamera = true;
  bool _isValidating = false;
  DateTime? _cooldownUntil;
  int _demoScanCycle = 0;

  @override
  void initState() {
    super.initState();
    QrValidationService.instance.fetchScanLogs();
  }

  @override
  void dispose() {
    _scannerController.dispose();
    _manualIdController.dispose();
    super.dispose();
  }

  Future<void> _restartCamera() async {
    try {
      await _scannerController.stop();
    } catch (_) {}
    try {
      await _scannerController.start();
    } catch (_) {}
  }

  Future<void> _validateAndShowModal(
    String rawCode, {
    required String method,
  }) async {
    if (_isValidating) return;
    setState(() => _isValidating = true);
    String? nextAction;
    ScanStatus? lastStatus;
    try {
      final outcome = await QrValidationService.instance.validateTicket(
        ticketCode: rawCode,
        method: method,
        officerName: 'Officer Wayan',
        checkpoint: 'Banjar Nyuh Port',
      );
      if (!mounted) return;
      lastStatus = outcome.result.status;
      nextAction = await _showValidationModal(
        outcome.result,
        fromServer: outcome.fromServer,
      );
    } finally {
      _cooldownUntil = DateTime.now().add(const Duration(seconds: 2));
      if (mounted) {
        setState(() => _isValidating = false);
      }
    }

    if (!mounted || nextAction != 'secondary') return;
    if (lastStatus == ScanStatus.invalid) {
      await Future<void>.delayed(const Duration(milliseconds: 120));
      if (mounted) _openManualInputModal();
    } else {
      context.go('/officer/activity');
    }
  }

  void _onBarcodeDetected(BarcodeCapture capture) {
    if (_isValidating || !_useLiveCamera) return;
    if (_cooldownUntil != null && DateTime.now().isBefore(_cooldownUntil!)) {
      return;
    }
    for (final barcode in capture.barcodes) {
      final raw = barcode.rawValue?.trim();
      if (raw != null && raw.isNotEmpty) {
        _validateAndShowModal(raw, method: 'qr_camera');
        return;
      }
    }
  }

  Future<void> _simulateQrScan() async {
    const sampleIds = [
      'NP-261124-0842', // Valid on first scan, Already Used on second scan!
      'NP-261112-0318', // Already Used
      'NP-261124-0999', // Invalid
    ];
    final code = sampleIds[_demoScanCycle % sampleIds.length];
    _demoScanCycle += 1;
    await _validateAndShowModal(code, method: 'qr_camera');
  }

  Future<void> _toggleFlash() async {
    setState(() => _flashOn = !_flashOn);
    if (_useLiveCamera) {
      try {
        await _scannerController.toggleTorch();
      } catch (_) {
        // Ignore on emulators without camera torch.
      }
    }
  }

  Future<void> _openServerUrlDialog() async {
    final ctrl = TextEditingController(text: PaymentService.instance.baseUrl);
    final saved = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('FastAPI Server URL'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Enter your laptop Wi-Fi IP and port (e.g. http://192.168.1.15:8000):',
              style: TextStyle(fontSize: 12),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: ctrl,
              keyboardType: TextInputType.url,
              decoration: const InputDecoration(
                hintText: 'http://192.168.1.15:8000',
                border: OutlineInputBorder(),
                isDense: true,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, ctrl.text),
            child: const Text('Save & Sync'),
          ),
        ],
      ),
    );
    if (saved != null && saved.trim().isNotEmpty && mounted) {
      PaymentService.instance.setBaseUrlOverride(saved);
      final summary = await QrValidationService.instance.fetchScanLogs();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            summary.fromServer
                ? 'Connected to ${PaymentService.instance.baseUrl}'
                : 'Could not reach ${PaymentService.instance.baseUrl}',
          ),
        ),
      );
      setState(() {});
    }
  }

  Future<void> _openManualInputModal() async {
    _manualIdController.text = 'NP-261124-0842';
    final submitted = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: const Color(0xB8071218),
      builder: (ctx) {
        final bottomInset = MediaQuery.viewInsetsOf(ctx).bottom;
        return SingleChildScrollView(
          child: Container(
            padding: EdgeInsets.fromLTRB(Sp.xl, 12, Sp.xl, bottomInset + Sp.xl),
            decoration: const BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(AppTheme.radiusSheet),
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 42,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.borderStrong,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: AppColors.softCoastalTint,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      alignment: Alignment.center,
                      child: const AppSvgIcon(
                        'keyboard_id',
                        size: 22,
                        color: AppColors.marineSlate,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Manual Ticket ID Input',
                            style: AppText.display(
                              20,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Fallback lookup when QR cannot be scanned.',
                            style: AppText.body(12, color: AppColors.textMuted),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 22),
                Text(
                  'Ticket Reference ID',
                  style: AppText.body(
                    12,
                    color: AppColors.textSlate,
                    weight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _manualIdController,
                  textCapitalization: TextCapitalization.characters,
                  style: AppText.display(
                    18,
                    color: AppColors.textPrimary,
                    letterSpacing: 1.0,
                  ),
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: AppColors.alabaster,
                    contentPadding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                      borderSide: const BorderSide(
                        color: AppColors.marineSlate,
                        width: 1.5,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                      borderSide: const BorderSide(
                        color: AppColors.marineSlate,
                        width: 1.8,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Format: NP-YYMMDD-XXXX  ·  Case-insensitive',
                  style: AppText.body(11, color: AppColors.textMuted),
                ),
                const SizedBox(height: 16),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
                  decoration: BoxDecoration(
                    color: AppColors.alabaster,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Text(
                    'System checks live validity & duplicate scan status.',
                    style: AppText.body(
                      11,
                      color: AppColors.textSecondary,
                      weight: FontWeight.w500,
                    ),
                  ),
                ),
                const SizedBox(height: 22),
                PrimaryButton(
                  text: 'Verify Ticket ID',
                  height: 48,
                  onPressed: () {
                    FocusManager.instance.primaryFocus?.unfocus();
                    Navigator.pop(ctx, _manualIdController.text);
                  },
                ),
                const SizedBox(height: 10),
                SecondaryPillButton(
                  text: 'Cancel',
                  height: 48,
                  onPressed: () {
                    FocusManager.instance.primaryFocus?.unfocus();
                    Navigator.pop(ctx);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );

    if (submitted != null && submitted.trim().isNotEmpty && mounted) {
      await Future<void>.delayed(const Duration(milliseconds: 120));
      if (!mounted) return;
      await _validateAndShowModal(submitted, method: 'manual_id');
    }
  }

  Future<String?> _showValidationModal(
    ScanValidationResult res, {
    bool fromServer = false,
  }) async {
    final (
      String tag,
      String title,
      String subtitle,
      Color accent,
      Color tint,
      String iconName,
      List<(String, String)> rows,
      String cta1,
      String cta2,
    ) = switch (res.status) {
      ScanStatus.valid => (
          'VALID TICKET',
          'Entry Approved',
          '${res.visitorCount} visitors successfully checked in.',
          AppColors.valid,
          AppColors.validBg,
          'valid_check',
          [
            ('Ticket ID', res.ticketId),
            ('Visitor', res.visitorLabel),
            ('Group Size', res.groupSize),
            ('Checked In', res.timestampLabel),
          ],
          'Scan Next Ticket',
          'View Scan Activity',
        ),
      ScanStatus.used => (
          'ALREADY USED',
          'Duplicate Scan Detected',
          'This pass cannot be used for entry again.',
          AppColors.warning,
          AppColors.warningBg,
          'used_alert',
          [
            ('Ticket ID', res.ticketId),
            ('Visitor', res.visitorLabel),
            ('Group Size', res.groupSize),
            ('First Scanned', res.timestampLabel),
          ],
          'Scan Another Ticket',
          'View Original Scan',
        ),
      ScanStatus.invalid => (
          'INVALID TICKET',
          'Ticket Not Found',
          'No matching booking. Do not allow entry.',
          AppColors.invalid,
          AppColors.invalidBg,
          'invalid_x',
          [
            ('Input ID', res.ticketId),
            ('Record Status', res.visitorLabel),
            ('Action', res.groupSize),
            ('Checkpoint', res.timestampLabel),
          ],
          'Try Scanning Again',
          'Enter Ticket ID Manually',
        ),
    };

    final action = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: const Color(0xB8071218),
      builder: (ctx) => Container(
        padding: const EdgeInsets.fromLTRB(Sp.xl, 12, Sp.xl, Sp.xl),
        decoration: const BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppTheme.radiusSheet),
          ),
        ),
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
              Center(
                child: Container(
                  width: 42,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.borderStrong,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Center(
                child: Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: tint,
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: AppSvgIcon(iconName, size: 26, color: accent),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                tag,
                textAlign: TextAlign.center,
                style: AppText.body(
                  11,
                  color: accent,
                  weight: FontWeight.w700,
                  letterSpacing: 1.1,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                title,
                textAlign: TextAlign.center,
                style: AppText.display(22, color: AppColors.textPrimary),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: AppText.body(13, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 6),
              Text(
                fromServer
                    ? 'Verified live via FastAPI Server'
                    : 'Verified via Local Demo Mode (server offline)',
                textAlign: TextAlign.center,
                style: AppText.body(11, color: AppColors.textMuted),
              ),
              const SizedBox(height: 18),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.alabaster,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  children: [
                    for (var i = 0; i < rows.length; i++) ...[
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            rows[i].$1,
                            style:
                                AppText.body(12, color: AppColors.textMuted),
                          ),
                          const SizedBox(width: 10),
                          Flexible(
                            child: Text(
                              rows[i].$2,
                              textAlign: TextAlign.right,
                              style: AppText.body(
                                12,
                                color: AppColors.textPrimary,
                                weight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (i < rows.length - 1) const SizedBox(height: 10),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 20),
              PrimaryButton(
                text: cta1,
                height: 48,
                onPressed: () => Navigator.pop(ctx, 'primary'),
              ),
              const SizedBox(height: 10),
              SecondaryPillButton(
                text: cta2,
                height: 48,
                onPressed: () => Navigator.pop(ctx, 'secondary'),
              ),
              ],
            ),
          ),
        ),
      ),
    );

    return action;
  }

  @override
  Widget build(BuildContext context) {
    final state = AppState.instance;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
      ),
      child: Scaffold(
        backgroundColor: AppColors.inkAbyss,
        body: SafeArea(
          bottom: false,
          child: ListenableBuilder(
            listenable: state,
            builder: (context, _) {
              return SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(Sp.xl, 12, Sp.xl, Sp.xl),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Top Bar: OFFICER MODE pill + Log out button (UC-04)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: AppColors.harborSlate,
                            borderRadius: BorderRadius.circular(13),
                            border: Border.all(color: AppColors.harborBorder),
                          ),
                          child: Text(
                            'OFFICER MODE',
                            style: AppText.body(
                              10,
                              color: AppColors.heroTint,
                              weight: FontWeight.w700,
                              letterSpacing: 0.7,
                            ),
                          ),
                        ),
                        OfficerLogoutPill(
                          onTap: () => context.go('/signin'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Scan Island Pass',
                      style: AppText.display(24, color: AppColors.white),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Container(
                          width: 7,
                          height: 7,
                          decoration: const BoxDecoration(
                            color: AppColors.onlineDot,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 7),
                        Expanded(
                          child: GestureDetector(
                            onTap: _openServerUrlDialog,
                            child: Text(
                              'Online · Banjar Nyuh Port · Tap to set Server IP',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppText.body(
                                12,
                                color: AppColors.heroMuted,
                                weight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        GestureDetector(
                          onTap: () =>
                              setState(() => _useLiveCamera = !_useLiveCamera),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.harborSlate,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: AppColors.harborBorder),
                            ),
                            child: Text(
                              _useLiveCamera ? 'Live Camera' : 'Demo Mode',
                              style: AppText.body(
                                10,
                                color: AppColors.heroTint,
                                weight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),

                    // Live QR Camera Preview (MobileScanner) with Emulator Demo Fallback
                    GestureDetector(
                      onTap: _useLiveCamera ? null : _simulateQrScan,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(24),
                        child: SizedBox(
                          height: 368,
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              if (_useLiveCamera)
                                MobileScanner(
                                  key: _scannerKey,
                                  controller: _scannerController,
                                  fit: BoxFit.cover,
                                  onDetect: _onBarcodeDetected,
                                  errorBuilder: (ctx, error, child) {
                                    final detail =
                                        error.errorDetails?.message?.trim();
                                    final msg = (detail != null &&
                                            detail.isNotEmpty)
                                        ? 'Camera (${error.errorCode.name}): $detail'
                                        : 'Camera (${error.errorCode.name}) · Tap to retry or switch to Demo Mode';
                                    return Stack(
                                      fit: StackFit.expand,
                                      children: [
                                        Image.asset(
                                          'assets/images/port_checkpoint.jpg',
                                          fit: BoxFit.cover,
                                        ),
                                        Container(
                                          color: AppColors.inkAbyss
                                              .withValues(alpha: 0.45),
                                        ),
                                        Positioned(
                                          top: 16,
                                          left: 20,
                                          right: 20,
                                          child: GestureDetector(
                                            onTap: _restartCamera,
                                            child: Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                      horizontal: 12,
                                                      vertical: 8),
                                              decoration: BoxDecoration(
                                                color: AppColors.inkAbyss
                                                    .withValues(alpha: 0.85),
                                                borderRadius:
                                                    BorderRadius.circular(12),
                                              ),
                                              child: Text(
                                                msg,
                                                textAlign: TextAlign.center,
                                                style: AppText.body(
                                                  11,
                                                  color: AppColors.white,
                                                  weight: FontWeight.w500,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    );
                                  },
                                )
                              else ...[
                                Image.asset(
                                  'assets/images/port_checkpoint.jpg',
                                  fit: BoxFit.cover,
                                ),
                                Container(
                                  color: AppColors.inkAbyss.withValues(
                                    alpha: _flashOn ? 0.18 : 0.38,
                                  ),
                                ),
                              ],
                              IgnorePointer(
                                child: Center(
                                  child: SvgPicture.string(
                                    _kOfficerReticleSvg,
                                    width: 210,
                                    height: 210,
                                  ),
                                ),
                              ),
                              if (_isValidating)
                                Container(
                                  color: AppColors.inkAbyss
                                      .withValues(alpha: 0.55),
                                  alignment: Alignment.center,
                                  child: const CircularProgressIndicator(
                                    color: AppColors.white,
                                  ),
                                ),
                              Positioned(
                                left: 32,
                                right: 32,
                                bottom: 20,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 14, vertical: 7),
                                  decoration: BoxDecoration(
                                    color: AppColors.inkAbyss
                                        .withValues(alpha: 0.78),
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: Text(
                                    _useLiveCamera
                                        ? 'Align visitor QR code inside frame'
                                        : 'Demo Mode · Tap frame to test server validation',
                                    textAlign: TextAlign.center,
                                    style: AppText.body(
                                      11,
                                      color: AppColors.heroText,
                                      weight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 18),

                    // Flash + Manual Input Row (UC-13)
                    Row(
                      children: [
                        GestureDetector(
                          onTap: _toggleFlash,
                          child: Container(
                            width: 52,
                            height: 48,
                            decoration: BoxDecoration(
                              color: _flashOn
                                  ? AppColors.heroText
                                  : AppColors.harborSlate,
                              borderRadius: BorderRadius.circular(16),
                              border:
                                  Border.all(color: AppColors.harborBorder),
                            ),
                            alignment: Alignment.center,
                            child: AppSvgIcon(
                              'flash',
                              size: 20,
                              color: _flashOn
                                  ? AppColors.marineSlate
                                  : AppColors.heroText,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: GestureDetector(
                            onTap: _openManualInputModal,
                            child: Container(
                              height: 48,
                              decoration: BoxDecoration(
                                color: AppColors.harborSlate,
                                borderRadius: BorderRadius.circular(16),
                                border:
                                    Border.all(color: AppColors.harborBorder),
                              ),
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 12),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const AppSvgIcon(
                                    'keyboard_id',
                                    size: 18,
                                    color: AppColors.heroText,
                                  ),
                                  const SizedBox(width: 10),
                                  Flexible(
                                    child: Text(
                                      'Enter Ticket ID Manually',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppText.display(
                                        13,
                                        color: AppColors.white,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),

                    // Today Counter Strip
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 14),
                      decoration: BoxDecoration(
                        color: AppColors.harborStrip,
                        borderRadius: BorderRadius.circular(15),
                        border:
                            Border.all(color: AppColors.harborStripBorder),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              '${state.officerCheckedInCount} visitors checked in today',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppText.body(
                                12,
                                color: AppColors.heroTint,
                                weight: FontWeight.w600,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Banjar Nyuh Port',
                            style: AppText.body(
                              11,
                              color: AppColors.heroAccent,
                              weight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

/// Shared Officer Log Out pill button (UC-04) used on Screens 13 & 18.
class OfficerLogoutPill extends StatelessWidget {
  const OfficerLogoutPill({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 30,
        padding: const EdgeInsets.symmetric(horizontal: 11),
        decoration: BoxDecoration(
          color: AppColors.harborSlate,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: AppColors.harborBorder),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const AppSvgIcon(
              'log_out',
              size: 14,
              color: AppColors.heroTint,
            ),
            const SizedBox(width: 6),
            Text(
              'Log out',
              style: AppText.body(
                11,
                color: AppColors.heroText,
                weight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

const String _kOfficerReticleSvg = '''
<svg width="210" height="210" viewBox="0 0 210 210" fill="none" xmlns="http://www.w3.org/2000/svg">
  <path d="M4 34V14C4 8.48 8.48 4 14 4H34" stroke="#FFFFFF" stroke-width="3.5" stroke-linecap="round"/>
  <path d="M176 4H196C201.52 4 206 8.48 206 14V34" stroke="#FFFFFF" stroke-width="3.5" stroke-linecap="round"/>
  <path d="M4 176V196C4 201.52 8.48 206 14 206H34" stroke="#FFFFFF" stroke-width="3.5" stroke-linecap="round"/>
  <path d="M176 206H196C201.52 206 206 201.52 206 196V176" stroke="#FFFFFF" stroke-width="3.5" stroke-linecap="round"/>
  <line x1="16" y1="105" x2="194" y2="105" stroke="#DCECF0" stroke-width="1.5" stroke-dasharray="5 5"/>
</svg>
''';
