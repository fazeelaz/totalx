import 'dart:convert';
import 'dart:typed_data';

class AppUser {
  static const olderFrom = 60;

  final String name, phone;
  final int age;
  final Uint8List? image;

  const AppUser({required this.name, required this.phone, required this.age, this.image});

  factory AppUser.fromMap(Map<String, dynamic> m) => AppUser(
        name: m['name'] ?? '',
        phone: m['phone'] ?? '',
        age: m['age'] ?? 0,
        image: m['image'] == null ? null : base64Decode(m['image']),
      );

  Map<String, dynamic> toMap() => {
        'name': name,
        'phone': phone,
        'age': age,
        'image': image == null ? null : base64Encode(image!),
        'isOlder': age >= olderFrom,
        'searchKeys': _searchKeys(),
      };

  // Every prefix of the full name, each word and the phone number.
  List<String> _searchKeys() {
    final full = name.toLowerCase();
    return {
      for (final term in [full, ...full.split(' '), phone])
        for (var i = 1; i <= term.length; i++) term.substring(0, i),
    }.toList();
  }
}
