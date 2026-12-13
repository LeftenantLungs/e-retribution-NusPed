import 'package:flutter/material.dart';

import '../app/theme.dart';

/// Full-width button with trailing arrow. Pass null onPressed to disable.
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({super.key, required this.text, this.onPressed});

  final String text;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      onPressed: onPressed,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(text),
          const SizedBox(width: Sp.sm),
          const Icon(Icons.arrow_forward, size: 20),
        ],
      ),
    );
  }
}
