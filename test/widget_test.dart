import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:totalx/main.dart';

void main() {
  testWidgets('shows the login view when signed out', (tester) async {
    await tester.pumpWidget(MyApp(authStateChanges: Stream<User?>.value(null)));
    await tester.pump();

    expect(find.text('Login or create an Account'), findsOneWidget);
    expect(find.bySemanticsLabel('Continue With Google'), findsOneWidget);
  });

  testWidgets('shows the account chooser from the sign-in button', (
    tester,
  ) async {
    await tester.pumpWidget(MyApp(authStateChanges: Stream<User?>.value(null)));
    await tester.pump();

    await tester.tap(find.bySemanticsLabel('Continue With Google'));
    await tester.pumpAndSettle();

    expect(find.text('Choose An Account'), findsOneWidget);
    expect(find.text('Continue with Google'), findsOneWidget);
    expect(find.text('Add Another Account'), findsOneWidget);
  });
}
