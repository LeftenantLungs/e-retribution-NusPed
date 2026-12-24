import 'package:material_ui/material_ui.dart';

import '../app/theme.dart';
import '../data/app_state.dart';

/// Segmented `ID | EN` pill toggle matching Figma dark-header and light-sheet variants.
class LanguageToggle extends StatelessWidget {
  const LanguageToggle({super.key, this.onDark = true});

  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final state = AppState.instance;
    return ListenableBuilder(
      listenable: state,
      builder: (context, _) {
        final current = state.language;
        return Container(
          height: onDark ? 28 : 32,
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            color: onDark ? AppColors.harborSlate : AppColors.border,
            borderRadius: BorderRadius.circular(16),
            border:
                onDark ? Border.all(color: AppColors.harborBorder) : null,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final code in const ['ID', 'EN'])
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => state.setLanguage(code),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 160),
                    curve: Curves.easeOut,
                    padding: EdgeInsets.symmetric(
                      horizontal: onDark ? 10 : 12,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: current == code
                          ? (onDark
                              ? AppColors.heroText
                              : AppColors.marineSlate)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: Center(
                      child: Text(
                        code,
                        style: AppText.body(
                          11,
                          weight: current == code
                              ? FontWeight.w700
                              : FontWeight.w600,
                          color: current == code
                              ? (onDark
                                  ? AppColors.marineSlate
                                  : AppColors.white)
                              : (onDark
                                  ? AppColors.heroAccent
                                  : AppColors.textSecondary),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
