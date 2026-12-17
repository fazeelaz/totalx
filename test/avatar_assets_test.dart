import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('bundles all provided profile images', (tester) async {
    const assets = [
      'assets/images/users/user_1.png',
      'assets/images/users/user_2.png',
      'assets/images/users/user_3.png',
      'assets/images/users/user_4.png',
      'assets/images/users/user_5.png',
      'assets/images/users/user_6.png',
      'assets/images/users/user_7.png',
      'assets/images/users/add_user_avatar.png',
    ];

    for (final asset in assets) {
      expect((await rootBundle.load(asset)).lengthInBytes, greaterThan(0));
    }
  });
}
