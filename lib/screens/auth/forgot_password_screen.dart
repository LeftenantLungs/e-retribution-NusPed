import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme.dart';
import '../../components/app_icon.dart';
import '../../components/app_text_field.dart';
import '../../components/language_toggle.dart';
import '../../components/primary_button.dart';

/// Screen 03 · Reset Password (UC-03).
class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _emailController =
      TextEditingController(text: 'alex.morgan@email.com');
  bool _sent = true;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.paddingOf(context).top;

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
                        height: 214 + topInset,
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            Image.asset(
                              'assets/images/kelingking_beach.jpg',
                              fit: BoxFit.cover,
                            ),
                            Container(
                              color: AppColors.inkAbyss.withValues(alpha: 0.82),
                            ),
                            SafeArea(
                              bottom: false,
                              child: Padding(
                                padding: const EdgeInsets.fromLTRB(
                                    Sp.xl, 12, Sp.xl, 34),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        GestureDetector(
                                          onTap: () => context.canPop()
                                              ? context.pop()
                                              : context.go('/signin'),
                                          behavior: HitTestBehavior.opaque,
                                          child: const Padding(
                                            padding:
                                                EdgeInsets.only(right: 12),
                                            child: AppSvgIcon(
                                              'arrow_back',
                                              size: 20,
                                              color: AppColors.heroText,
                                            ),
                                          ),
                                        ),
                                        const BrandMarkRow(onDark: true),
                                        const Spacer(),
                                        const LanguageToggle(onDark: true),
                                      ],
                                    ),
                                    const Spacer(),
                                    Text(
                                      'Reset password',
                                      style: AppText.display(
                                        26,
                                        color: AppColors.white,
                                        height: 1.2,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      'Enter your account email and we will send a\nsecure password reset link.',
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
                                Sp.xl, 28, Sp.xl, Sp.xl),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                AppTextField(
                                  label: 'Email address',
                                  hint: 'alex.morgan@email.com',
                                  svgIcon: 'email',
                                  keyboardType: TextInputType.emailAddress,
                                  controller: _emailController,
                                ),
                                const SizedBox(height: 22),
                                PrimaryButton(
                                  text: 'Send Reset Link',
                                  onPressed: () {
                                    setState(() => _sent = true);
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                          'Password reset link sent to your email.',
                                        ),
                                      ),
                                    );
                                  },
                                ),
                                if (_sent) ...[
                                  const SizedBox(height: 24),
                                  Container(
                                    padding: const EdgeInsets.all(16),
                                    decoration: BoxDecoration(
                                      color: AppColors.softCoastalTint,
                                      borderRadius: BorderRadius.circular(16),
                                      border: Border.all(
                                        color: AppColors.softCoastalBorder,
                                      ),
                                    ),
                                    child: Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        const Padding(
                                          padding: EdgeInsets.only(top: 2),
                                          child: AppSvgIcon(
                                            'email',
                                            size: 20,
                                            color: AppColors.marineSlate,
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                'Check your inbox',
                                                style: AppText.display(
                                                  14,
                                                  color: AppColors.textPrimary,
                                                ),
                                              ),
                                              const SizedBox(height: 6),
                                              Text(
                                                "Your secure reset link expires in 30 minutes.\nCan't find it? Check your spam folder.",
                                                style: AppText.body(
                                                  12,
                                                  color:
                                                      AppColors.textSecondary,
                                                  height: 1.45,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                                const SizedBox(height: 28),
                                Center(
                                  child: TextButton(
                                    onPressed: () => context.go('/signin'),
                                    child: Text(
                                      'Back to Sign In',
                                      style: AppText.body(
                                        13,
                                        color: AppColors.coastalAccent,
                                        weight: FontWeight.w600,
                                      ),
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
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
