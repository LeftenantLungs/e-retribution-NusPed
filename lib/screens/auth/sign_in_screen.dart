import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/strings.dart';
import '../../app/theme.dart';
import '../../components/app_text_field.dart';
import '../../components/language_toggle.dart';
import '../../components/primary_button.dart';

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.sizeOf(context).height;
    final heroHeight = math.max(280.0, screenHeight * 0.35);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.transparent,
      ),
      child: Scaffold(
        backgroundColor: AppColors.white,
        body: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: IntrinsicHeight(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildHero(heroHeight),
                      const _DiamondPatternStrip(),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(
                            Sp.xl,
                            Sp.lg,
                            Sp.xl,
                            Sp.xl,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                S.signInHeadline.replaceFirst(', ', ',\n'),
                                style: const TextStyle(
                                  fontSize: 29,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.navyDark,
                                  height: 1.18,
                                  letterSpacing: -0.5,
                                ),
                              ),
                              const SizedBox(height: 10),
                              const Text(
                                S.signInSubtitle,
                                style: TextStyle(
                                  fontSize: 14,
                                  color: AppColors.midGrey,
                                  height: 1.4,
                                ),
                              ),
                              const SizedBox(height: Sp.xl),
                              AppTextField(
                                label: S.emailLabel,
                                hint: S.emailHint,
                                leadingIcon: Icons.mail_outlined,
                                keyboardType: TextInputType.emailAddress,
                                controller: _emailController,
                              ),
                              const SizedBox(height: Sp.lg),
                              AppTextField(
                                label: S.passwordLabel,
                                hint: S.passwordHint,
                                leadingIcon: Icons.lock_outline_rounded,
                                isPassword: true,
                                controller: _passwordController,
                              ),
                              const SizedBox(height: Sp.xs),
                              Align(
                                alignment: Alignment.centerRight,
                                child: TextButton(
                                  onPressed: () => context.push('/forgot'),
                                  style: TextButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: Sp.xs,
                                      vertical: Sp.sm,
                                    ),
                                    minimumSize: Size.zero,
                                    tapTargetSize:
                                        MaterialTapTargetSize.shrinkWrap,
                                  ),
                                  child: const Text(
                                    S.forgotPasswordLink,
                                    style: TextStyle(
                                      fontSize: 13.5,
                                      color: AppColors.navyDark,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: Sp.lg),
                              PrimaryButton(
                                text: S.signInButton,
                                onPressed: () => context.go('/home'),
                              ),
                              const SizedBox(height: 22),
                              Wrap(
                                alignment: WrapAlignment.center,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                spacing: 14,
                                runSpacing: Sp.xs,
                                children: [
                                  Text(
                                    S.newHerePrefix.trim(),
                                    style: const TextStyle(
                                      fontSize: 13.5,
                                      color: AppColors.midGrey,
                                    ),
                                  ),
                                  GestureDetector(
                                    onTap: () => context.push('/register'),
                                    child: const Text(
                                      S.createAccountLink,
                                      style: TextStyle(
                                        fontSize: 13.5,
                                        color: AppColors.navyDark,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const Spacer(),
                              const SizedBox(height: Sp.xl),
                              const SafeArea(
                                top: false,
                                child: Column(
                                  children: [
                                    Text(
                                      S.govName,
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                        letterSpacing: 0.6,
                                        color: AppColors.teal,
                                      ),
                                    ),
                                    SizedBox(height: Sp.xs),
                                    Text(
                                      S.govTagline,
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: AppColors.midGrey,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildHero(double height) {
    return SizedBox(
      height: height,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            'assets/images/nusa_penida_hero.jpg',
            fit: BoxFit.cover,
            alignment: Alignment.center,
            errorBuilder: (context, error, stackTrace) => const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFF4B89A6), Color(0xFF102A3A)],
                ),
              ),
            ),
          ),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: [0.0, 0.36, 0.70, 1.0],
                colors: [
                  Color(0x0D000000),
                  Color(0x28102B3C),
                  Color(0x94102B3C),
                  Color(0xDE0E2634),
                ],
              ),
            ),
          ),
          const Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: _DiamondPatternStrip(onDark: true),
          ),
          SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(Sp.xl, Sp.md, Sp.xl, 22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Align(
                    alignment: Alignment.topRight,
                    child: LanguageToggle(),
                  ),
                  const Spacer(),
                  const _WaveMark(width: 30, height: 18),
                  const SizedBox(height: 12),
                  const Text(
                    S.heroTitle,
                    style: TextStyle(
                      fontSize: 34,
                      fontWeight: FontWeight.w800,
                      color: AppColors.white,
                      letterSpacing: -0.6,
                      height: 1.08,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    S.heroSubtitle,
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.2,
                      color: AppColors.white.withValues(alpha: 0.92),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    S.heroTagline,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w400,
                      color: AppColors.white.withValues(alpha: 0.88),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Two stacked smooth wave lines matching the Nusa Penida brand mark.
class _WaveMark extends StatelessWidget {
  const _WaveMark({required this.width, required this.height});

  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(width, height),
      painter: _WaveMarkPainter(),
    );
  }
}

class _WaveMarkPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    void drawWave(double yCenter) {
      final amp = size.height * 0.16;
      final path = Path()
        ..moveTo(0, yCenter)
        ..cubicTo(
          size.width * 0.18,
          yCenter - amp * 2,
          size.width * 0.32,
          yCenter + amp * 2,
          size.width * 0.5,
          yCenter,
        )
        ..cubicTo(
          size.width * 0.68,
          yCenter - amp * 2,
          size.width * 0.82,
          yCenter + amp * 2,
          size.width,
          yCenter,
        );
      canvas.drawPath(path, paint);
    }

    drawWave(size.height * 0.28);
    drawWave(size.height * 0.72);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Subtle Balinese geometric diamond trim along the hero/body seam.
class _DiamondPatternStrip extends StatelessWidget {
  const _DiamondPatternStrip({this.onDark = false});

  final bool onDark;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 12,
      width: double.infinity,
      child: CustomPaint(painter: _DiamondPatternPainter(onDark: onDark)),
    );
  }
}

class _DiamondPatternPainter extends CustomPainter {
  const _DiamondPatternPainter({required this.onDark});

  final bool onDark;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = onDark
          ? AppColors.sandPattern.withValues(alpha: 0.22)
          : AppColors.sandPattern
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    const tileWidth = 30.0;
    const halfTile = tileWidth / 2;
    final halfH = size.height * 0.7;

    for (double x = -halfTile; x < size.width + tileWidth; x += tileWidth) {
      final cx = x + halfTile;
      final path = onDark
          ? (Path()
            ..moveTo(cx - halfTile * 0.55, size.height)
            ..lineTo(cx, size.height - halfH)
            ..lineTo(cx + halfTile * 0.55, size.height))
          : (Path()
            ..moveTo(cx - halfTile * 0.55, 0)
            ..lineTo(cx, halfH)
            ..lineTo(cx + halfTile * 0.55, 0));
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _DiamondPatternPainter oldDelegate) =>
      oldDelegate.onDark != onDark;
}
