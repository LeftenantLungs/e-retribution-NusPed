import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme.dart';
import '../../components/language_toggle.dart';

/// Shared top bar with a back arrow and [LanguageToggle] for sub-auth screens.
class AuthTopBar extends StatelessWidget {
  const AuthTopBar({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Sp.sm, vertical: Sp.xs),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back, color: AppColors.black),
            onPressed: () =>
                context.canPop() ? context.pop() : context.go('/signin'),
          ),
          const Padding(
            padding: EdgeInsets.only(right: Sp.sm),
            child: LanguageToggle(),
          ),
        ],
      ),
    );
  }
}
