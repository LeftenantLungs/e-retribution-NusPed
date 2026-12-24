import 'package:material_ui/material_ui.dart';

import '../app/theme.dart';
import 'app_icon.dart';

/// Input field matching the redesigned Figma spec (`#F7F9FB` fill, `#E2E8F0` border,
/// radius 14, custom Figma SVG leading icon, optional verified check or password eye).
class AppTextField extends StatefulWidget {
  const AppTextField({
    super.key,
    required this.label,
    required this.svgIcon,
    this.hint,
    this.helperText,
    this.isPassword = false,
    this.verified = false,
    this.keyboardType,
    this.controller,
    this.onChanged,
  });

  final String label;
  final String svgIcon;
  final String? hint;
  final String? helperText;
  final bool isPassword;
  final bool verified;
  final TextInputType? keyboardType;
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  bool _obscured = true;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.label,
          style: AppText.body(
            12,
            color: AppColors.textSlate,
            weight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: widget.controller,
          keyboardType: widget.keyboardType,
          obscureText: widget.isPassword && _obscured,
          onChanged: widget.onChanged,
          style: AppText.body(
            13,
            color: AppColors.textPrimary,
            weight: FontWeight.w500,
          ),
          decoration: InputDecoration(
            hintText: widget.hint,
            helperText: widget.helperText,
            helperStyle: AppText.body(11, color: AppColors.textMuted),
            isDense: true,
            prefixIcon: Padding(
              padding: const EdgeInsets.only(left: 14, right: 10),
              child: AppSvgIcon(
                widget.svgIcon,
                size: 18,
                color: AppColors.textMuted,
              ),
            ),
            prefixIconConstraints:
                const BoxConstraints(minWidth: 42, minHeight: 46),
            suffixIcon: widget.isPassword
                ? IconButton(
                    icon: Icon(
                      _obscured
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                      size: 18,
                      color: AppColors.textMuted,
                    ),
                    onPressed: () => setState(() => _obscured = !_obscured),
                  )
                : widget.verified
                    ? const Padding(
                        padding: EdgeInsets.only(right: 12),
                        child: AppSvgIcon(
                          'check',
                          size: 16,
                          color: AppColors.valid,
                        ),
                      )
                    : null,
            suffixIconConstraints:
                const BoxConstraints(minWidth: 34, minHeight: 46),
          ),
        ),
      ],
    );
  }
}
