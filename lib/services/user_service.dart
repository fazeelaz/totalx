import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/app_user.dart';

enum AgeFilter { all, older, younger }

typedef UserPage = ({List<AppUser> users, DocumentSnapshot? last, bool hasMore});

class UserService {
  static const pageSize = 10;

  static const _sampleUsers = [
    AppUser(
      name: 'Martin Dekidis',
      phone: '0000000001',
      age: 54,
      imageAsset: 'assets/images/users/user_1.png',
    ),
    AppUser(
      name: 'Marilyn Beezer',
      phone: '0000000002',
      age: 34,
      imageAsset: 'assets/images/users/user_2.png',
    ),
    AppUser(
      name: 'Christofer Lipshutz',
      phone: '0000000003',
      age: 34,
      imageAsset: 'assets/images/users/user_3.png',
    ),
    AppUser(
      name: 'Wilson Botosh',
      phone: '0000000004',
      age: 64,
      imageAsset: 'assets/images/users/user_4.png',
    ),
    AppUser(
      name: 'Anika Saris',
      phone: '0000000005',
      age: 43,
      imageAsset: 'assets/images/users/user_5.png',
    ),
    AppUser(
      name: 'Phillip Gouse',
      phone: '0000000006',
      age: 62,
      imageAsset: 'assets/images/users/user_6.png',
    ),
    AppUser(
      name: 'Wilson Bergson',
      phone: '0000000007',
      age: 35,
      imageAsset: 'assets/images/users/user_7.png',
    ),
  ];

  final Set<String> _checkedForSamples = {};
  final _firestore = FirebaseFirestore.instance;

  // Each signed-in account sees only its own list.
  CollectionReference<Map<String, dynamic>> _ref(String uid) =>
      _firestore.collection('accounts/$uid/users');

  Future<UserPage> fetch(String uid,
      {required String search, required AgeFilter filter, DocumentSnapshot? after}) async {
    if (after == null && search.isEmpty && filter == AgeFilter.all) {
      await _ensureSampleUsers(uid);
    }

    Query<Map<String, dynamic>> q = _ref(uid);
    if (search.isNotEmpty) q = q.where('searchKeys', arrayContains: search);
    if (filter != AgeFilter.all) {
      q = q.where('isOlder', isEqualTo: filter == AgeFilter.older);
    }
    q = q.orderBy('createdAt', descending: true).limit(pageSize);
    if (after != null) q = q.startAfterDocument(after);
    final docs = (await q.get()).docs;
    return (
      users: docs.map((d) => AppUser.fromMap(d.data())).toList(),
      last: docs.isEmpty ? after : docs.last,
      hasMore: docs.length == pageSize,
    );
  }

  Future<void> _ensureSampleUsers(String uid) async {
    if (!_checkedForSamples.add(uid)) return;

    try {
      final users = _ref(uid);
      final batch = _firestore.batch();
      if ((await users.limit(1).get()).docs.isEmpty) {
        for (var i = 0; i < _sampleUsers.length; i++) {
          batch.set(_sampleRef(users, i), _sampleData(i));
        }
        await batch.commit();
        return;
      }

      final sampleRefs = List.generate(
        _sampleUsers.length,
        (i) => _sampleRef(users, i),
      );
      final sampleDocs = await Future.wait(sampleRefs.map((ref) => ref.get()));
      if (!sampleDocs.any((doc) => doc.exists)) return;

      var hasUpdates = false;
      for (var i = 0; i < _sampleUsers.length; i++) {
        final doc = sampleDocs[i];
        if (doc.exists) {
          if (doc.data()?['imageAsset'] != _sampleUsers[i].imageAsset) {
            batch.update(sampleRefs[i], {
              'imageAsset': _sampleUsers[i].imageAsset,
            });
            hasUpdates = true;
          }
        } else {
          batch.set(sampleRefs[i], _sampleData(i));
          hasUpdates = true;
        }
      }
      if (hasUpdates) await batch.commit();
    } catch (_) {
      _checkedForSamples.remove(uid);
      rethrow;
    }
  }

  DocumentReference<Map<String, dynamic>> _sampleRef(
    CollectionReference<Map<String, dynamic>> users,
    int index,
  ) => users.doc('sample-${index + 1}');

  Map<String, dynamic> _sampleData(int index) => {
    ..._sampleUsers[index].toMap(),
    'createdAt': Timestamp.fromDate(
      DateTime.utc(2026, 1, 1, 0, 0, _sampleUsers.length - index),
    ),
  };

  Future<void> add(String uid, AppUser user) async {
    await _ref(uid)
        .add({...user.toMap(), 'createdAt': Timestamp.now()})
        .timeout(const Duration(seconds: 15));
  }
}
