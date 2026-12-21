import 'package:material_ui/material_ui.dart';

import '../app/theme.dart';

class FilterChipRow extends StatelessWidget {
  const FilterChipRow({
    super.key,
    required this.options,
    required this.selected,
    required this.onSelected,
  });

  final List<String> options;
  final String selected;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final o in options)
            Padding(
              padding: const EdgeInsets.only(right: Sp.sm),
              child: ChoiceChip(
                label: Text(o),
                selected: o == selected,
                showCheckmark: false,
                labelStyle: TextStyle(
                  color: o == selected ? AppColors.white : AppColors.black,
                ),
                onSelected: (_) => onSelected(o),
              ),
            ),
        ],
      ),
    );
  }
}
