import 'package:material_ui/material_ui.dart';

/// Full-width navy button with centered label and right-aligned chevron.
/// Pass null [onPressed] to disable.
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({super.key, required this.text, this.onPressed});

  final String text;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      onPressed: onPressed,
      child: SizedBox(
        width: double.infinity,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Text(text),
            const Align(
              alignment: Alignment.centerRight,
              child: Icon(Icons.chevron_right_rounded, size: 22),
            ),
          ],
        ),
      ),
    );
  }
}
