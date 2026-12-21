import 'package:material_ui/material_ui.dart';

import '../app/theme.dart';

class ImagePlaceholder extends StatelessWidget {
  const ImagePlaceholder({super.key, this.label, this.height = 160});

  final String? label;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.lightGrey,
        borderRadius: BorderRadius.circular(AppTheme.radius),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.image_outlined, size: 32, color: AppColors.midGrey),
          if (label != null) ...[
            const SizedBox(height: Sp.sm),
            Text(label!,
                style: const TextStyle(color: AppColors.midGrey, fontSize: 12)),
          ],
        ],
      ),
    );
  }
}
