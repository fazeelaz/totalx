import 'dart:convert';
import 'dart:typed_data';

class AppUser {
  static const olderFrom = 60;

  final String name, phone;
  final int age;
  final String? documentId;
  final Uint8List? image;
  final String? imageAsset;

  const AppUser(
      {required this.name,
      required this.phone,
      required this.age,
      this.documentId,
      this.image,
      this.imageAsset});

  factory AppUser.fromMap(Map<String, dynamic> m) => AppUser(
        name: m['name'] ?? '',
        phone: m['phone'] ?? '',
        age: m['age'] ?? 0,
        documentId: m['documentId'] as String?,
        image: m['image'] == null ? null : base64Decode(m['image']),
        imageAsset: m['imageAsset'] as String?,
      );

  Map<String, dynamic> toMap() => {
        'name': name,
        'phone': phone,
        'age': age,
        'image': image == null ? null : base64Encode(image!),
        'imageAsset': imageAsset,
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
