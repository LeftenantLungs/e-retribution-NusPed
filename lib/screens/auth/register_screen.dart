import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../app/strings.dart';
import '../../app/theme.dart';
import '../../components/app_text_field.dart';
import '../../components/primary_button.dart';
import 'auth_top_bar.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  static const _countries = [
    'Indonesia',
    'Australia',
    'Singapore',
    'United Kingdom',
    'United States',
    'Japan',
    'Germany',
    'France',
    'Other',
  ];

  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  String? _nationality;
  bool _agreed = false;

  bool get _canSubmit =>
      _nameController.text.trim().isNotEmpty &&
      _emailController.text.trim().isNotEmpty &&
      _passwordController.text.isNotEmpty &&
      _nationality != null &&
      _agreed;

  @override
  void initState() {
    super.initState();
    for (final c in [_nameController, _emailController, _passwordController]) {
      c.addListener(_onFormChanged);
    }
  }

  void _onFormChanged() => setState(() {});

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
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
                    Text(
                      S.registerHeadline,
                      style: t.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppColors.black,
                      ),
                    ),
                    const SizedBox(height: Sp.xs),
                    Text(
                      S.registerSubtitle,
                      style: t.bodyMedium?.copyWith(color: AppColors.midGrey),
                    ),
                    const SizedBox(height: Sp.xl),
                    AppTextField(
                      label: S.fullNameLabel,
                      hint: S.fullNameHint,
                      leadingIcon: Icons.person_outline,
                      controller: _nameController,
                    ),
                    const SizedBox(height: Sp.lg),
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
                      helperText: S.passwordHelper,
                      leadingIcon: Icons.lock_outline,
                      isPassword: true,
                      controller: _passwordController,
                    ),
                    const SizedBox(height: Sp.lg),
                    const Text(
                      S.nationalityLabel,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.black,
                      ),
                    ),
                    const SizedBox(height: Sp.sm),
                    DropdownButtonFormField<String>(
                      initialValue: _nationality,
                      hint: const Text(S.nationalityHint),
                      decoration: const InputDecoration(
                        prefixIcon:
                            Icon(Icons.public, color: AppColors.midGrey),
                      ),
                      items: _countries
                          .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                          .toList(),
                      onChanged: (v) => setState(() => _nationality = v),
                    ),
                    const SizedBox(height: Sp.lg),
                    CheckboxListTile(
                      value: _agreed,
                      onChanged: (v) => setState(() => _agreed = v ?? false),
                      contentPadding: EdgeInsets.zero,
                      controlAffinity: ListTileControlAffinity.leading,
                      activeColor: AppColors.darkGrey,
                      title: const Text(
                        S.agreeTerms,
                        style: TextStyle(fontSize: 13, color: AppColors.black),
                      ),
                    ),
                    const SizedBox(height: Sp.lg),
                    PrimaryButton(
                      text: S.createAccountButton,
                      onPressed: _canSubmit ? () => context.go('/home') : null,
                    ),
                    const SizedBox(height: Sp.lg),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text(
                          S.alreadyRegisteredPrefix,
                          style: TextStyle(color: AppColors.midGrey),
                        ),
                        GestureDetector(
                          onTap: () => context.go('/signin'),
                          child: const Text(
                            S.signInLink,
                            style: TextStyle(
                              color: AppColors.black,
                              fontWeight: FontWeight.w700,
                              decoration: TextDecoration.underline,
                            ),
                          ),
                        ),
                      ],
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
