import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme.dart';

/// Temporary page: shows only the route name, plus links on auth routes
/// so every route can be reached during testing.
class RouteStubScreen extends StatelessWidget {
  const RouteStubScreen({super.key, required this.routeName});

  final String routeName;

  static const _authRoutes = ['/signin', '/register', '/forgot'];

  @override
  Widget build(BuildContext context) {
    final isAuth = _authRoutes.contains(routeName);
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(routeName,
                  style: Theme.of(context).textTheme.headlineMedium),
              if (isAuth) ...[
                const SizedBox(height: Sp.xl),
                for (final r in [..._authRoutes, '/home'])
                  if (r != routeName)
                    TextButton(
                      onPressed: () => context.go(r),
                      child: Text('Go to $r'),
                    ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
