import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:totalx/main.dart';

void main() {
  testWidgets('shows the login view when signed out', (tester) async {
    await tester.pumpWidget(MyApp(authStateChanges: Stream<User?>.value(null)));
    await tester.pump();

    expect(find.text('Login or create an Account'), findsOneWidget);
    expect(find.bySemanticsLabel('Continue With Google'), findsOneWidget);
    expect(find.text('Choose An Account'), findsNothing);
    expect(find.text('exampleexample@gmail.com'), findsNothing);
  });
}
