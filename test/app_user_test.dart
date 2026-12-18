import 'package:flutter_test/flutter_test.dart';
import 'package:totalx/models/app_user.dart';

void main() {
  test('classifies age 60 as older and age 59 as younger', () {
    const younger = AppUser(name: 'Younger', phone: '0000000001', age: 59);
    const older = AppUser(name: 'Older', phone: '0000000002', age: 60);

    expect(younger.toMap()['isOlder'], isFalse);
    expect(older.toMap()['isOlder'], isTrue);
  });

  test('preserves a bundled avatar path when converting to and from Firestore', () {
    const user = AppUser(
      name: 'Martin Dekidis',
      phone: '0000000001',
      age: 54,
      imageAsset: 'assets/images/users/user_1.png',
    );

    expect(AppUser.fromMap(user.toMap()).imageAsset, user.imageAsset);
  });

  test('creates case-insensitive name and phone prefixes for searching', () {
    const user = AppUser(name: 'Sam Rivera', phone: '5550100', age: 34);
    final searchKeys = user.toMap()['searchKeys'] as List<String>;

    expect(searchKeys, containsAll(['s', 'sam', 'r', 'rive', '555', '5550100']));
  });
}
