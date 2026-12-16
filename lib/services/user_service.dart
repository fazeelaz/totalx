import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/app_user.dart';

enum AgeFilter { all, older, younger }

typedef UserPage = ({List<AppUser> users, DocumentSnapshot? last, bool hasMore});

class UserService {
  static const pageSize = 10;

  // Each signed-in account sees only its own list.
  CollectionReference<Map<String, dynamic>> _ref(String uid) =>
      FirebaseFirestore.instance.collection('accounts/$uid/users');

  Future<UserPage> fetch(String uid,
      {required String search, required AgeFilter filter, DocumentSnapshot? after}) async {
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

  Future<void> add(String uid, AppUser user) =>
      _ref(uid).add({...user.toMap(), 'createdAt': Timestamp.now()});
}
