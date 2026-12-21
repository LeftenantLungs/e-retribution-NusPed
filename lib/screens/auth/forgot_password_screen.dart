import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../app/strings.dart';
import '../../app/theme.dart';
import '../../components/app_text_field.dart';
import '../../components/image_placeholder.dart';
import '../../components/primary_button.dart';
import '../../components/section_card.dart';
import 'auth_top_bar.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _emailController = TextEditingController();
  bool _sent = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const AuthTopBar(),
              Padding(
                padding: const EdgeInsets.fromLTRB(Sp.xl, Sp.sm, Sp.xl, Sp.xl),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const ImagePlaceholder(
                      label: S.forgotBannerLabel,
                      height: 156,
                    ),
                    const SizedBox(height: Sp.xl),
                    Text(
                      S.forgotHeadline,
                      style: t.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppColors.black,
                      ),
                    ),
                    const SizedBox(height: Sp.xs),
                    Text(
                      S.forgotBody,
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
                    const SizedBox(height: Sp.xl),
                    PrimaryButton(
                      text: S.sendResetLinkButton,
                      onPressed: () => setState(() => _sent = true),
                    ),
                    if (_sent) ...[
                      const SizedBox(height: Sp.lg),
                      const SectionCard(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(Icons.mark_email_read_outlined,
                                color: AppColors.darkGrey),
                            SizedBox(width: Sp.md),
                            Expanded(
                              child: Text(
                                S.resetSentMessage,
                                style: TextStyle(
                                  fontSize: 13,
                                  color: AppColors.black,
                                  height: 1.4,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: Sp.lg),
                    Center(
                      child: TextButton(
                        onPressed: () => context.go('/signin'),
                        child: const Text(
                          S.backToSignIn,
                          style: TextStyle(
                            color: AppColors.black,
                            fontWeight: FontWeight.w700,
                            decoration: TextDecoration.underline,
                          ),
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
    );
  }
}
