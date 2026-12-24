import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:nusa_penida_eretribution/app/router.dart';
import 'package:nusa_penida_eretribution/main.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('Redesigned Login -> Tourist 5-tab flow & Officer flow work',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.reset);

    appRouter.go('/signin');
    await tester.pumpWidget(const NusaPenidaApp());
    await tester.pumpAndSettle();

    // Screen 01 · Welcome & Login
    expect(find.text('Welcome to\nNusa Penida'), findsOneWidget);
    expect(find.text('Sign in to your account'), findsOneWidget);
    expect(find.text('Sign In'), findsOneWidget);

    // Sign in as Tourist -> Screen 04 · Home
    await tester.tap(find.text('Sign In'));
    await tester.pumpAndSettle();

    expect(find.text('Discover\nNusa Penida'), findsOneWidget);
    expect(find.text('Official Retribution Rates'), findsOneWidget);
    expect(find.text('Rp 10,000'), findsOneWidget); // Domestic Child synced rate

    // Verify 5-tab navbar (Home, Explore, Book, Tickets, Profile — NO Crowd)
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Explore'), findsOneWidget);
    expect(find.text('Book'), findsOneWidget);
    expect(find.text('Tickets'), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);
    expect(find.text('Crowd'), findsNothing);

    // Navigate to Book Pass tab (Screen 06)
    await tester.tap(find.text('Book'));
    await tester.pumpAndSettle();
    expect(find.text('Book Island Pass'), findsOneWidget);
    expect(find.text('STEP 1 / 3'), findsOneWidget);

    // Navigate to Tickets tab (Screens 10 & 11)
    await tester.tap(find.text('Tickets'));
    await tester.pumpAndSettle();
    expect(find.text('Nusa Penida Island Pass'), findsOneWidget);
    expect(find.text('Save Ticket for Offline Use'), findsOneWidget);

    // Toggle History tab
    await tester.tap(find.text('History'));
    await tester.pumpAndSettle();
    expect(find.text('TRANSACTION HISTORY · 2026'), findsOneWidget);
    expect(find.text('Refunded'), findsOneWidget);

    // Navigate to Profile tab (Screen 12)
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Account Details'), findsOneWidget);
    expect(find.text('Log Out'), findsOneWidget);

    // Verify Field Officer Scanner flow (Screens 13–18)
    appRouter.go('/officer/scanner');
    await tester.pumpAndSettle();
    expect(find.text('OFFICER MODE'), findsOneWidget);
    expect(find.text('Scan Island Pass'), findsOneWidget);
    expect(find.text('Enter Ticket ID Manually'), findsOneWidget);
    expect(find.text('Log out'), findsOneWidget);

    // Open Manual Ticket ID modal (Screen 14)
    await tester.tap(find.text('Enter Ticket ID Manually'));
    await tester.pumpAndSettle();
    expect(find.text('Manual Ticket ID Input'), findsOneWidget);
    expect(find.text('Verify Ticket ID'), findsOneWidget);
  });
}
