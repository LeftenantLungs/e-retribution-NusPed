import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme.dart';
import '../../components/app_icon.dart';
import '../../components/app_text_field.dart';
import '../../components/language_toggle.dart';
import '../../components/primary_button.dart';
import '../../data/app_state.dart';

/// Screen 12 · My Profile (UC-10 Profile & Language, UC-04 Log Out).
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  late final TextEditingController _nationalityController;
  late final TextEditingController _passportController;

  @override
  void initState() {
    super.initState();
    final state = AppState.instance;
    _nameController = TextEditingController(text: state.fullName);
    _emailController = TextEditingController(text: state.email);
    _nationalityController = TextEditingController(text: state.nationality);
    _passportController = TextEditingController(text: state.idPassport);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _nationalityController.dispose();
    _passportController.dispose();
    super.dispose();
  }

  Future<void> _confirmLogOut() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'Log out of your account?',
          style: AppText.display(17, color: AppColors.textPrimary),
        ),
        content: Text(
          'You can sign back in anytime to view your digital passes.',
          style: AppText.body(13, color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(
              'Cancel',
              style: AppText.body(
                13,
                color: AppColors.textSecondary,
                weight: FontWeight.w600,
              ),
            ),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.invalid,
              foregroundColor: AppColors.white,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Log Out'),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      context.go('/signin');
    }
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
        body: ListenableBuilder(
          listenable: state,
          builder: (context, _) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SafeArea(
                  bottom: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(Sp.xl, 10, Sp.xl, 22),
                    child: Column(
                      children: [
                        const BrandCenterWordmark(),
                        const SizedBox(height: 18),
                        Row(
                          children: [
                            Container(
                              width: 56,
                              height: 56,
                              decoration: BoxDecoration(
                                color: AppColors.harborSlate,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: const Color(0xFF345E73),
                                  width: 1.5,
                                ),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                state.initials,
                                style: AppText.display(
                                  18,
                                  color: AppColors.heroText,
                                ),
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    state.fullName,
                                    style: AppText.display(
                                      21,
                                      color: AppColors.white,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    'Tourist Account  ·  Verified Pass Holder',
                                    style: AppText.body(
                                      12,
                                      color: AppColors.heroMuted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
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
                    child: SingleChildScrollView(
                      padding:
                          const EdgeInsets.fromLTRB(Sp.xl, 22, Sp.xl, Sp.xl),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Account Details',
                                style: AppText.display(
                                  15,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              Text(
                                'Auto-saved',
                                style: AppText.body(
                                  11,
                                  color: AppColors.valid,
                                  weight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          AppTextField(
                            label: 'Full Name',
                            svgIcon: 'profile',
                            verified: true,
                            controller: _nameController,
                            onChanged: (v) => state.updateProfile(name: v),
                          ),
                          const SizedBox(height: 14),
                          AppTextField(
                            label: 'Email Address',
                            svgIcon: 'email',
                            verified: true,
                            keyboardType: TextInputType.emailAddress,
                            controller: _emailController,
                            onChanged: (v) => state.updateProfile(mail: v),
                          ),
                          const SizedBox(height: 14),
                          AppTextField(
                            label: 'Nationality',
                            svgIcon: 'language',
                            controller: _nationalityController,
                            onChanged: (v) => state.updateProfile(country: v),
                          ),
                          const SizedBox(height: 14),
                          AppTextField(
                            label: 'ID / Passport Number',
                            svgIcon: 'passport_id',
                            verified: true,
                            controller: _passportController,
                            onChanged: (v) => state.updateProfile(passport: v),
                          ),
                          const SizedBox(height: 20),

                          // Language Preference Card (UC-10)
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 12),
                            decoration: BoxDecoration(
                              color: AppColors.alabaster,
                              borderRadius: BorderRadius.circular(15),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: Row(
                              children: [
                                const AppSvgIcon(
                                  'language',
                                  size: 19,
                                  color: AppColors.marineSlate,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    'App Language',
                                    style: AppText.display(
                                      13,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                ),
                                const LanguageToggle(onDark: false),
                              ],
                            ),
                          ),

                          const SizedBox(height: 22),

                          // Log Out Button (UC-04)
                          SecondaryPillButton(
                            text: 'Log Out',
                            leadingSvgIcon: 'log_out',
                            foregroundColor: AppColors.invalid,
                            backgroundColor: AppColors.white,
                            borderColor: AppColors.border,
                            onPressed: _confirmLogOut,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
