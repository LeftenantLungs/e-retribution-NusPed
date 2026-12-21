import 'package:material_ui/material_ui.dart';

import '../../app/strings.dart';
import '../../app/theme.dart';

class ComingSoonScreen extends StatelessWidget {
  const ComingSoonScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return SafeArea(
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.construction_outlined,
                size: 48, color: AppColors.midGrey),
            const SizedBox(height: Sp.lg),
            Text(S.comingSoonTitle, style: t.headlineSmall),
            const SizedBox(height: Sp.sm),
            Text(S.comingSoonBody,
                style: t.bodyMedium?.copyWith(color: AppColors.midGrey)),
          ],
        ),
      ),
    );
  }
}
