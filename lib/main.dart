import 'package:material_ui/material_ui.dart';

import 'app/router.dart';
import 'app/strings.dart';
import 'app/theme.dart';

void main() => runApp(const NusaPenidaApp());

class NusaPenidaApp extends StatelessWidget {
  const NusaPenidaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: S.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      routerConfig: appRouter,
    );
  }
}
