import 'package:material_ui/material_ui.dart';

import '../app/theme.dart';

class SectionCard extends StatelessWidget {
  const SectionCard({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(Sp.lg),
        child: child,
      ),
    );
  }
}
