import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme.dart';
import '../../components/app_icon.dart';
import '../../components/app_text_field.dart';
import '../../components/language_toggle.dart';
import '../../components/primary_button.dart';
import '../../data/app_state.dart';

/// Screen 01 · Welcome & Login (UC-01 — Tourist & Field Officer shared entry point).
class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final _emailController =
      TextEditingController(text: 'alex.morgan@email.com');
  final _passwordController = TextEditingController(text: '••••••••••••');

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _handleSignIn() {
    final email = _emailController.text.trim().toLowerCase();
    // FYP1 Scope: Admin Portal is reserved for FYP2 (BIT305) and kept inaccessible.
    if (email.contains('admin')) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppColors.marineSlate,
          content: Text(
            'Admin Portal is reserved for FYP2 (BIT305).',
            style: AppText.body(12.5, color: AppColors.white),
          ),
        ),
      );
      return;
    }
    // UC-01 shared entry point auto-routing:
    // Field Officers (e.g. wayan@klungkungkab.go.id / officer) route straight to Scanner.
    if (email.contains('officer') ||
        email.contains('wayan') ||
        email.endsWith('@klungkungkab.go.id')) {
      context.go('/officer/scanner');
      return;
    }
    if (email.isNotEmpty) {
      AppState.instance.updateProfile(mail: _emailController.text.trim());
    }
    context.go('/home');
  }

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.paddingOf(context).top;
    final heroHeight = 250.0 + topInset;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
      ),
      child: Scaffold(
        backgroundColor: AppColors.inkAbyss,
        body: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: IntrinsicHeight(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SizedBox(
                        height: heroHeight,
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            Image.asset(
                              'assets/images/kelingking_beach.jpg',
                              fit: BoxFit.cover,
                            ),
                            const DecoratedBox(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  stops: [0.0, 0.55, 1.0],
                                  colors: [
                                    Color(0xC70B1A22),
                                    Color(0xAD0B1A22),
                                    Color(0xF50B1A22),
                                  ],
                                ),
                              ),
                            ),
                            SafeArea(
                              bottom: false,
                              child: Padding(
                                padding: const EdgeInsets.fromLTRB(
                                    Sp.xl, 12, Sp.xl, 36),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        BrandMarkRow(onDark: true),
                                        LanguageToggle(onDark: true),
                                      ],
                                    ),
                                    const Spacer(),
                                    Text(
                                      'Welcome to\nNusa Penida',
                                      style: AppText.display(
                                        30,
                                        color: AppColors.white,
                                        height: 1.16,
                                      ),
                                    ),
                                    const SizedBox(height: 10),
                                    Text(
                                      'Sign in to book island passes or validate\nofficial Nusa Penida tourism tickets.',
                                      style: AppText.body(
                                        13,
                                        color: AppColors.heroSub,
                                        height: 1.45,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: Transform.translate(
                          offset: const Offset(0, -24),
                          child: Container(
                            decoration: const BoxDecoration(
                              color: AppColors.white,
                              borderRadius: BorderRadius.vertical(
                                top: Radius.circular(AppTheme.radiusSheet),
                              ),
                            ),
                            padding: const EdgeInsets.fromLTRB(
                                Sp.xl, 28, Sp.xl, Sp.lg),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Text(
                                  'Sign in to your account',
                                  style: AppText.display(
                                    18,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Tourist & Field Officer shared entry point',
                                  style: AppText.body(
                                    12,
                                    color: AppColors.textMuted,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Row(
                                  children: [
                                    for (final entry in const [
                                      ('Tourist', 'alex.morgan@email.com'),
                                      ('Officer', 'wayan@klungkungkab.go.id'),
                                    ]) ...[
                                      Expanded(
                                        child: GestureDetector(
                                          onTap: () => setState(() {
                                            _emailController.text = entry.$2;
                                          }),
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(
                                                vertical: 7),
                                            decoration: BoxDecoration(
                                              color: _emailController.text
                                                          .trim()
                                                          .toLowerCase() ==
                                                      entry.$2
                                                  ? AppColors.softCoastalTint
                                                  : AppColors.alabaster,
                                              borderRadius:
                                                  BorderRadius.circular(10),
                                              border: Border.all(
                                                color: _emailController.text
                                                            .trim()
                                                            .toLowerCase() ==
                                                        entry.$2
                                                    ? AppColors.marineSlate
                                                    : AppColors.border,
                                              ),
                                            ),
                                            child: Text(
                                              entry.$1,
                                              textAlign: TextAlign.center,
                                              style: AppText.body(
                                                11.5,
                                                weight: FontWeight.w700,
                                                color: AppColors.marineSlate,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                      if (entry.$1 != 'Officer')
                                        const SizedBox(width: 8),
                                    ],
                                  ],
                                ),
                                const SizedBox(height: 18),
                                AppTextField(
                                  label: 'Email address',
                                  hint: 'alex.morgan@email.com',
                                  svgIcon: 'email',
                                  keyboardType: TextInputType.emailAddress,
                                  controller: _emailController,
                                ),
                                const SizedBox(height: 16),
                                AppTextField(
                                  label: 'Password',
                                  hint: 'Enter your password',
                                  svgIcon: 'lock_pay',
                                  isPassword: true,
                                  controller: _passwordController,
                                ),
                                const SizedBox(height: 8),
                                Align(
                                  alignment: Alignment.centerRight,
                                  child: TextButton(
                                    onPressed: () => context.push('/forgot'),
                                    style: TextButton.styleFrom(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 4, vertical: 6),
                                      minimumSize: Size.zero,
                                      tapTargetSize:
                                          MaterialTapTargetSize.shrinkWrap,
                                    ),
                                    child: Text(
                                      'Forgot password?',
                                      style: AppText.body(
                                        12,
                                        color: AppColors.coastalAccent,
                                        weight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 18),
                                PrimaryButton(
                                  text: 'Sign In',
                                  onPressed: _handleSignIn,
                                ),
                                const SizedBox(height: 24),
                                const Divider(
                                    height: 1, color: AppColors.border),
                                const SizedBox(height: 20),
                                Wrap(
                                  alignment: WrapAlignment.center,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  spacing: 4,
                                  runSpacing: 4,
                                  children: [
                                    Text(
                                      'New to Nusa Penida?',
                                      style: AppText.body(
                                        13,
                                        color: AppColors.textSecondary,
                                        weight: FontWeight.w500,
                                      ),
                                    ),
                                    GestureDetector(
                                      onTap: () => context.push('/register'),
                                      child: Text(
                                        'Create account',
                                        style: AppText.body(
                                          13,
                                          color: AppColors.marineSlate,
                                          weight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const Spacer(),
                                const SizedBox(height: 28),
                                SafeArea(
                                  top: false,
                                  child: Column(
                                    children: [
                                      Text(
                                        'DINAS PARIWISATA KABUPATEN KLUNGKUNG',
                                        textAlign: TextAlign.center,
                                        style: AppText.body(
                                          10,
                                          color: AppColors.textSubtle,
                                          weight: FontWeight.w600,
                                          letterSpacing: 0.8,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        'Official Tourism E-Retribution · Bali, Indonesia',
                                        textAlign: TextAlign.center,
                                        style: AppText.body(
                                          11,
                                          color: AppColors.textSubtle,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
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
}
