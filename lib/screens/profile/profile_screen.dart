import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../app/strings.dart';
import '../../app/theme.dart';
import '../../components/language_toggle.dart';
import '../../components/section_card.dart';
import '../../data/user.dart';

enum _ProfileField { fullName, email, nationality, passportId }

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  late final TextEditingController _passportController;
  late String _nationality;
  _ProfileField? _editing;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: sampleUser.fullName);
    _emailController = TextEditingController(text: sampleUser.email);
    _passportController = TextEditingController(text: sampleUser.passportId);
    _nationality = sampleUser.nationality;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passportController.dispose();
    super.dispose();
  }

  void _toggleEdit(_ProfileField field) {
    setState(() {
      _editing = _editing == field ? null : field;
    });
  }

  Future<void> _confirmLogOut() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTheme.radius),
        ),
        title: const Text(
          S.logOutDialogTitle,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColors.black,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text(
              S.cancel,
              style: TextStyle(color: AppColors.midGrey),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text(
              S.logOutButton,
              style: TextStyle(
                color: AppColors.black,
                fontWeight: FontWeight.w700,
              ),
            ),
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
    final t = Theme.of(context).textTheme;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(Sp.lg),
        children: [
          Text(
            S.profileTitle,
            style: t.headlineMedium?.copyWith(
              fontWeight: FontWeight.w800,
              color: AppColors.black,
            ),
          ),
          const SizedBox(height: Sp.xs),
          Text(
            S.profileSubtitle,
            style: t.bodyMedium?.copyWith(color: AppColors.midGrey),
          ),
          const SizedBox(height: Sp.lg),
          SectionCard(
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(AppTheme.radius),
                    border: Border.all(color: AppColors.lightGrey),
                  ),
                  child: const Icon(
                    Icons.verified_user_outlined,
                    color: AppColors.darkGrey,
                  ),
                ),
                const SizedBox(width: Sp.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _nameController.text.trim().isEmpty
                            ? sampleUser.fullName
                            : _nameController.text,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppColors.black,
                        ),
                      ),
                      const SizedBox(height: Sp.xs),
                      const Text(
                        S.profileAccountCaption,
                        style: TextStyle(fontSize: 13, color: AppColors.midGrey),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: Sp.lg),
          _EditableTextField(
            label: S.fullNameLabel,
            icon: Icons.person_outline,
            controller: _nameController,
            isEditing: _editing == _ProfileField.fullName,
            onToggle: () => _toggleEdit(_ProfileField.fullName),
          ),
          const SizedBox(height: Sp.md),
          _EditableTextField(
            label: S.emailLabel,
            icon: Icons.mail_outline,
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            isEditing: _editing == _ProfileField.email,
            onToggle: () => _toggleEdit(_ProfileField.email),
          ),
          const SizedBox(height: Sp.md),
          _NationalityField(
            value: _nationality,
            isEditing: _editing == _ProfileField.nationality,
            onChanged: (v) {
              if (v != null) setState(() => _nationality = v);
            },
            onToggle: () => _toggleEdit(_ProfileField.nationality),
          ),
          const SizedBox(height: Sp.md),
          _EditableTextField(
            label: S.passportLabel,
            icon: Icons.badge_outlined,
            controller: _passportController,
            isEditing: _editing == _ProfileField.passportId,
            onToggle: () => _toggleEdit(_ProfileField.passportId),
          ),
          const SizedBox(height: Sp.sm),
          const Text(
            S.changesSavedHelper,
            style: TextStyle(fontSize: 12, color: AppColors.midGrey),
          ),
          const SizedBox(height: Sp.lg),
          const SectionCard(
            child: Row(
              children: [
                Icon(Icons.language, color: AppColors.darkGrey),
                SizedBox(width: Sp.md),
                Expanded(
                  child: Text(
                    S.languageLabel,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: AppColors.black,
                    ),
                  ),
                ),
                LanguageToggle(),
              ],
            ),
          ),
          const SizedBox(height: Sp.xl),
          OutlinedButton.icon(
            onPressed: _confirmLogOut,
            icon: const Icon(Icons.logout, size: 20),
            label: const Text(
              S.logOutButton,
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
            ),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
              foregroundColor: AppColors.black,
              backgroundColor: AppColors.white,
              side: const BorderSide(color: AppColors.darkGrey),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppTheme.radius),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EditableTextField extends StatelessWidget {
  const _EditableTextField({
    required this.label,
    required this.icon,
    required this.controller,
    required this.isEditing,
    required this.onToggle,
    this.keyboardType,
  });

  final String label;
  final IconData icon;
  final TextEditingController controller;
  final bool isEditing;
  final VoidCallback onToggle;
  final TextInputType? keyboardType;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppColors.black,
          ),
        ),
        const SizedBox(height: Sp.sm),
        TextField(
          controller: controller,
          readOnly: !isEditing,
          keyboardType: keyboardType,
          decoration: InputDecoration(
            prefixIcon: Icon(icon, color: AppColors.midGrey),
            suffixIcon: IconButton(
              icon: Icon(
                isEditing ? Icons.check : Icons.edit_outlined,
                color: isEditing ? AppColors.black : AppColors.midGrey,
              ),
              onPressed: onToggle,
            ),
          ),
        ),
      ],
    );
  }
}

class _NationalityField extends StatelessWidget {
  const _NationalityField({
    required this.value,
    required this.isEditing,
    required this.onChanged,
    required this.onToggle,
  });

  final String value;
  final bool isEditing;
  final ValueChanged<String?> onChanged;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          S.nationalityLabel,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppColors.black,
          ),
        ),
        const SizedBox(height: Sp.sm),
        if (isEditing)
          DropdownButtonFormField<String>(
            initialValue: value,
            decoration: InputDecoration(
              prefixIcon: const Icon(Icons.public, color: AppColors.midGrey),
              suffixIcon: IconButton(
                icon: const Icon(Icons.check, color: AppColors.black),
                onPressed: onToggle,
              ),
            ),
            items: sampleCountries
                .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                .toList(),
            onChanged: onChanged,
          )
        else
          TextFormField(
            key: ValueKey(value),
            initialValue: value,
            readOnly: true,
            decoration: InputDecoration(
              prefixIcon: const Icon(Icons.public, color: AppColors.midGrey),
              suffixIcon: IconButton(
                icon: const Icon(Icons.edit_outlined, color: AppColors.midGrey),
                onPressed: onToggle,
              ),
            ),
          ),
      ],
    );
  }
}
