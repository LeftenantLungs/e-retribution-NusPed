import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme.dart';
import '../../components/app_icon.dart';
import '../../components/app_text_field.dart';
import '../../components/language_toggle.dart';
import '../../components/primary_button.dart';
import '../../data/app_state.dart';

/// Screen 02 · Create Account (UC-02 — Tourist Registration).
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  static const _countries = [
    'Australia',
    'Indonesia',
    'Singapore',
    'United Kingdom',
    'United States',
    'Japan',
    'Germany',
    'France',
    'Other',
  ];

  final _nameController = TextEditingController(text: 'Alex Morgan');
  final _emailController =
      TextEditingController(text: 'alex.morgan@email.com');
  final _passwordController = TextEditingController();
  String _nationality = 'Australia';
  bool _agreed = true;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_agreed) return;
    AppState.instance.updateProfile(
      name: _nameController.text.trim().isEmpty
          ? 'Alex Morgan'
          : _nameController.text.trim(),
      mail: _emailController.text.trim().isEmpty
          ? 'alex.morgan@email.com'
          : _emailController.text.trim(),
      country: _nationality,
    );
    context.go('/home');
  }

  @override
  Widget build(BuildContext context) {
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
                      SafeArea(
                        bottom: false,
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(
                              Sp.xl, 12, Sp.xl, 22),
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
                                      padding: EdgeInsets.only(right: 12),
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
                              const SizedBox(height: 22),
                              Text(
                                'Create account',
                                style: AppText.display(
                                  24,
                                  color: AppColors.white,
                                  height: 1.2,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'Set up your tourist profile for faster island entry.',
                                style: AppText.body(
                                  13,
                                  color: AppColors.heroMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      Expanded(
                        child: Container(
                          decoration: const BoxDecoration(
                            color: AppColors.white,
                            borderRadius: BorderRadius.vertical(
                              top: Radius.circular(AppTheme.radiusSheet),
                            ),
                          ),
                          padding: const EdgeInsets.fromLTRB(
                              Sp.xl, 24, Sp.xl, Sp.xl),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              AppTextField(
                                label: 'Full name',
                                hint: 'Alex Morgan',
                                svgIcon: 'profile',
                                verified: _nameController.text.trim().isNotEmpty,
                                controller: _nameController,
                                onChanged: (_) => setState(() {}),
                              ),
                              const SizedBox(height: 16),
                              AppTextField(
                                label: 'Email address',
                                hint: 'alex.morgan@email.com',
                                svgIcon: 'email',
                                keyboardType: TextInputType.emailAddress,
                                verified: _emailController.text.contains('@'),
                                controller: _emailController,
                                onChanged: (_) => setState(() {}),
                              ),
                              const SizedBox(height: 16),
                              AppTextField(
                                label: 'Password',
                                hint: 'Create a strong password',
                                helperText:
                                    'At least 8 characters, including a number.',
                                svgIcon: 'lock_pay',
                                isPassword: true,
                                controller: _passwordController,
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'Nationality',
                                style: AppText.body(
                                  12,
                                  color: AppColors.textSlate,
                                  weight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(height: 6),
                              DropdownButtonFormField<String>(
                                initialValue: _nationality,
                                icon: const Icon(
                                  Icons.keyboard_arrow_down_rounded,
                                  color: AppColors.textMuted,
                                ),
                                style: AppText.body(
                                  13,
                                  color: AppColors.textPrimary,
                                  weight: FontWeight.w500,
                                ),
                                decoration: const InputDecoration(
                                  isDense: true,
                                  prefixIcon: Padding(
                                    padding:
                                        EdgeInsets.only(left: 14, right: 10),
                                    child: AppSvgIcon(
                                      'language',
                                      size: 18,
                                      color: AppColors.textMuted,
                                    ),
                                  ),
                                  prefixIconConstraints: BoxConstraints(
                                      minWidth: 42, minHeight: 46),
                                ),
                                items: _countries
                                    .map((c) => DropdownMenuItem(
                                          value: c,
                                          child: Text(c),
                                        ))
                                    .toList(),
                                onChanged: (v) {
                                  if (v != null) {
                                    setState(() => _nationality = v);
                                  }
                                },
                              ),
                              const SizedBox(height: 20),
                              GestureDetector(
                                onTap: () => setState(() => _agreed = !_agreed),
                                behavior: HitTestBehavior.opaque,
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    Container(
                                      width: 18,
                                      height: 18,
                                      decoration: BoxDecoration(
                                        color: _agreed
                                            ? AppColors.marineSlate
                                            : AppColors.white,
                                        borderRadius: BorderRadius.circular(5),
                                        border: Border.all(
                                          color: _agreed
                                              ? AppColors.marineSlate
                                              : AppColors.borderStrong,
                                        ),
                                      ),
                                      child: _agreed
                                          ? const Center(
                                              child: AppSvgIcon(
                                                'check',
                                                size: 12,
                                                color: AppColors.white,
                                              ),
                                            )
                                          : null,
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Text(
                                        'I agree to the Terms of Service & Privacy Policy.',
                                        style: AppText.body(
                                          12,
                                          color: AppColors.textSecondary,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 24),
                              PrimaryButton(
                                text: 'Create Account',
                                onPressed: _agreed ? _submit : null,
                              ),
                              const SizedBox(height: 20),
                              SafeArea(
                                top: false,
                                child: Wrap(
                                  alignment: WrapAlignment.center,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  spacing: 4,
                                  runSpacing: 4,
                                  children: [
                                    Text(
                                      'Already registered?',
                                      style: AppText.body(
                                        13,
                                        color: AppColors.textSecondary,
                                        weight: FontWeight.w500,
                                      ),
                                    ),
                                    GestureDetector(
                                      onTap: () => context.go('/signin'),
                                      child: Text(
                                        'Sign in',
                                        style: AppText.body(
                                          13,
                                          color: AppColors.marineSlate,
                                          weight: FontWeight.w700,
                                        ),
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
}
