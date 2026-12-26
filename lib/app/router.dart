import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../components/app_bottom_bar.dart';
import '../screens/admin/admin_forecast_screen.dart';
import '../screens/admin/admin_logs_screen.dart';
import '../screens/admin/admin_manage_screen.dart';
import '../screens/admin/admin_summary_screen.dart';
import '../screens/admin/admin_users_screen.dart';
import '../screens/auth/forgot_password_screen.dart';
import '../screens/auth/register_screen.dart';
import '../screens/auth/sign_in_screen.dart';
import '../screens/book/book_pass_screen.dart';
import '../screens/book/checkout_screen.dart';
import '../screens/book/midtrans_payment_screen.dart';
import '../screens/book/payment_confirmed_screen.dart';
import '../screens/book/visitor_details_screen.dart';
import '../screens/explore/destination_detail_screen.dart';
import '../screens/explore/explore_screen.dart';
import '../screens/home/home_screen.dart';
import '../screens/officer/officer_activity_screen.dart';
import '../screens/officer/officer_scanner_screen.dart';
import '../screens/profile/profile_screen.dart';
import '../screens/tickets/tickets_screen.dart';
import '../services/payment_service.dart';

final GlobalKey<NavigatorState> _rootKey = GlobalKey<NavigatorState>();

final GoRouter appRouter = GoRouter(
  navigatorKey: _rootKey,
  initialLocation: '/signin',
  routes: [
    // Auth Flow (Screens 01–03)
    GoRoute(path: '/signin', builder: (_, __) => const SignInScreen()),
    GoRoute(path: '/register', builder: (_, __) => const RegisterScreen()),
    GoRoute(path: '/forgot', builder: (_, __) => const ForgotPasswordScreen()),

    // Tourist 5-Tab Shell (Home · Explore · Book · Tickets · Profile — No Crowd)
    StatefulShellRoute.indexedStack(
      builder: (context, state, shell) => Scaffold(
        body: shell,
        bottomNavigationBar: TouristBottomNav(
          currentIndex: shell.currentIndex,
          onTap: (i) =>
              shell.goBranch(i, initialLocation: i == shell.currentIndex),
        ),
      ),
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(path: '/home', builder: (_, __) => const HomeScreen()),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/explore',
              builder: (_, __) => const ExploreScreen(),
              routes: [
                GoRoute(
                  path: ':id',
                  builder: (_, state) => DestinationDetailScreen(
                    placeId: state.pathParameters['id'] ?? 'kelingking',
                  ),
                ),
              ],
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/book',
              builder: (_, __) => const BookPassScreen(),
              routes: [
                GoRoute(
                  path: 'details',
                  builder: (_, __) => const VisitorDetailsScreen(),
                ),
                GoRoute(
                  path: 'checkout',
                  builder: (_, __) => const CheckoutScreen(),
                ),
                GoRoute(
                  path: 'pay',
                  builder: (_, state) => MidtransPaymentScreen(
                    session: state.extra! as MidtransCheckoutSession,
                  ),
                ),
                GoRoute(
                  path: 'confirmed',
                  builder: (_, __) => const PaymentConfirmedScreen(),
                ),
              ],
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/tickets',
              builder: (_, __) => const TicketsScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/profile',
              builder: (_, __) => const ProfileScreen(),
            ),
          ],
        ),
      ],
    ),

    // Field Officer 2-Tab Shell (Scanner · Scan Activity — Screens 13–18)
    StatefulShellRoute.indexedStack(
      builder: (context, state, shell) => Scaffold(
        body: shell,
        bottomNavigationBar: OfficerBottomNav(
          currentIndex: shell.currentIndex,
          onTap: (i) =>
              shell.goBranch(i, initialLocation: i == shell.currentIndex),
        ),
      ),
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/officer/scanner',
              builder: (_, __) => const OfficerScannerScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/officer/activity',
              builder: (_, __) => const OfficerActivityScreen(),
            ),
          ],
        ),
      ],
    ),

    // Admin 5-Tab Shell (Summary · Forecast · Manage · Logs · Users — UC-16 to UC-24)
    StatefulShellRoute.indexedStack(
      builder: (context, state, shell) => Scaffold(
        body: shell,
        bottomNavigationBar: AdminBottomNav(
          currentIndex: shell.currentIndex,
          onTap: (i) =>
              shell.goBranch(i, initialLocation: i == shell.currentIndex),
        ),
      ),
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/admin/summary',
              builder: (_, __) => const AdminSummaryScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/admin/forecast',
              builder: (_, __) => const AdminForecastScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/admin/manage',
              builder: (_, __) => const AdminManageScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/admin/logs',
              builder: (_, __) => const AdminLogsScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/admin/users',
              builder: (_, __) => const AdminUsersScreen(),
            ),
          ],
        ),
      ],
    ),
  ],
);
