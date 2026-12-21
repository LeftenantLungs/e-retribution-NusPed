import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:nusa_penida_eretribution/app/strings.dart';
import 'package:nusa_penida_eretribution/main.dart';

void main() {
  testWidgets('Sign in screen renders key elements and toggles work',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const NusaPenidaApp());
    await tester.pumpAndSettle();

    expect(find.text(S.heroTitle), findsOneWidget);
    expect(find.text(S.heroSubtitle), findsOneWidget);
    expect(find.text(S.heroTagline), findsOneWidget);
    expect(find.text(S.langId), findsOneWidget);
    expect(find.text(S.langEn), findsOneWidget);
    expect(find.text(S.emailLabel), findsOneWidget);
    expect(find.text(S.passwordLabel), findsOneWidget);
    expect(find.text(S.forgotPasswordLink), findsOneWidget);
    expect(find.text(S.signInButton), findsOneWidget);
    expect(find.text(S.createAccountLink), findsOneWidget);
    expect(find.text(S.govName), findsOneWidget);
    expect(find.text(S.govTagline), findsOneWidget);

    // Toggle language pill
    await tester.tap(find.text(S.langId));
    await tester.pumpAndSettle();

    // Toggle password visibility
    expect(find.byIcon(Icons.visibility_outlined), findsOneWidget);
    await tester.tap(find.byIcon(Icons.visibility_outlined));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.visibility_off_outlined), findsOneWidget);
  });
}
