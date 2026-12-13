import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../app/strings.dart';
import '../../app/theme.dart';
import '../../components/app_text_field.dart';
import '../../components/image_placeholder.dart';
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
    final heroHeight =
        math.max(260.0, MediaQuery.sizeOf(context).height * 0.40);
    final t = Theme.of(context).textTheme;

    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildHero(heroHeight, t),
            Padding(
              padding: const EdgeInsets.all(Sp.xl),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    S.signInHeadline,
                    style: t.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: AppColors.black,
                    ),
                  ),
                  const SizedBox(height: Sp.xs),
                  Text(
                    S.signInSubtitle,
                    style: t.bodyMedium?.copyWith(color: AppColors.midGrey),
                  ),
                  const SizedBox(height: Sp.xl),
                  AppTextField(
                    label: S.emailLabel,
                    hint: S.emailHint,
                    leadingIcon: Icons.mail_outline,
                    keyboardType: TextInputType.emailAddress,
                    controller: _emailController,
                  ),
                  const SizedBox(height: Sp.lg),
                  AppTextField(
                    label: S.passwordLabel,
                    hint: S.passwordHint,
                    leadingIcon: Icons.lock_outline,
                    isPassword: true,
                    controller: _passwordController,
                  ),
                  const SizedBox(height: Sp.sm),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () => context.push('/forgot'),
                      child: const Text(
                        S.forgotPasswordLink,
                        style: TextStyle(
                          color: AppColors.darkGrey,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: Sp.md),
                  PrimaryButton(
                    text: S.signInButton,
                    onPressed: () => context.go('/home'),
                  ),
                  const SizedBox(height: Sp.lg),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        S.newHerePrefix,
                        style: TextStyle(color: AppColors.midGrey),
                      ),
                      GestureDetector(
                        onTap: () => context.push('/register'),
                        child: const Text(
                          S.createAccountLink,
                          style: TextStyle(
                            color: AppColors.black,
                            fontWeight: FontWeight.w700,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: Sp.xxl),
                  const Divider(),
                  const SizedBox(height: Sp.lg),
                  const Text(
                    S.govName,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.1,
                      color: AppColors.darkGrey,
                    ),
                  ),
                  const SizedBox(height: Sp.xs),
                  const Text(
                    S.govTagline,
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 12, color: AppColors.midGrey),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHero(double height, TextTheme t) {
    return SizedBox(
      height: height,
      child: Stack(
        fit: StackFit.expand,
        children: [
          ImagePlaceholder(height: height),
          SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.all(Sp.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Align(
                    alignment: Alignment.topRight,
                    child: LanguageToggle(),
                  ),
                  const Spacer(),
                  const Text(
                    S.heroSubtitle,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.4,
                      color: AppColors.darkGrey,
                    ),
                  ),
                  const SizedBox(height: Sp.xs),
                  Text(
                    S.heroTitle,
                    style: t.headlineLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: AppColors.black,
                    ),
                  ),
                  const SizedBox(height: Sp.xs),
                  const Text(
                    S.heroTagline,
                    style: TextStyle(
                      fontSize: 13,
                      color: AppColors.darkGrey,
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
