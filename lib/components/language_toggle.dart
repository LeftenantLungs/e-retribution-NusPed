import 'package:flutter/material.dart';

import '../app/strings.dart';
import '../app/theme.dart';

/// "ID | EN" segmented control. Visual state only; no locale change.
class LanguageToggle extends StatefulWidget {
  const LanguageToggle({super.key});

  @override
  State<LanguageToggle> createState() => _LanguageToggleState();
}

class _LanguageToggleState extends State<LanguageToggle> {
  int _selected = 1; // EN

  @override
  Widget build(BuildContext context) {
    const labels = [S.langId, S.langEn];
    return Container(
      padding: const EdgeInsets.all(Sp.xs),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(Sp.xl),
        border: Border.all(color: AppColors.lightGrey),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < labels.length; i++)
            GestureDetector(
              onTap: () => setState(() => _selected = i),
              child: Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: Sp.lg, vertical: Sp.xs + 2),
                decoration: BoxDecoration(
                  color: _selected == i
                      ? AppColors.darkGrey
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(Sp.lg),
                ),
                child: Text(
                  labels[i],
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: _selected == i
                        ? AppColors.white
                        : AppColors.midGrey,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
