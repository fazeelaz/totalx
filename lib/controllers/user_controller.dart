import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import '../models/app_user.dart';
import '../services/user_service.dart';

class UserController extends ChangeNotifier {
  final _service = UserService();
  final _uid = FirebaseAuth.instance.currentUser!.uid;

  final List<AppUser> users = [];
  AgeFilter filter = AgeFilter.all;
  String _search = '';
  String? error;
  bool loading = false, hasMore = true;

  DocumentSnapshot? _last;
  Timer? _debounce;
  int _request = 0; // lets newer queries discard stale responses
  bool _disposed = false;

  UserController() {
    refresh();
  }

  Future<void> refresh() {
    if (_disposed) return Future<void>.value();
    _request++;
    users.clear();
    _last = null;
    hasMore = true;
    loading = false;
    return loadMore();
  }

  Future<void> loadMore() async {
    if (_disposed || loading || !hasMore) return;
    final request = _request;
    loading = true;
    error = null;
    notifyListeners();
    try {
      final page = await _service.fetch(_uid,
          search: _search, filter: filter, after: _last);
      if (_disposed || request != _request) return;
      users.addAll(page.users);
      _last = page.last;
      hasMore = page.hasMore;
    } catch (e) {
      debugPrint('Load failed: $e'); // missing-index links appear here
      if (_disposed || request != _request) return;
      error = 'Could not load users.';
    }
    loading = false;
    notifyListeners();
  }

  void search(String text) {
    if (_disposed) return;
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      if (_disposed) return;
      _search = text.trim().toLowerCase();
      refresh();
    });
  }

  bool clearSearch() {
    _debounce?.cancel();
    _debounce = null;
    final hadSearch = _search.isNotEmpty;
    _search = '';
    return hadSearch;
  }

  void setFilter(AgeFilter value) {
    if (_disposed) return;
    filter = value;
    refresh();
  }

  Future<void> addUser(AppUser user) async {
    await _service.add(_uid, user);
  }

  Future<void> deleteUser(AppUser user) async {
    final documentId = user.documentId;
    if (documentId == null) {
      throw StateError('Cannot delete a user without a Firestore document ID.');
    }

    await _service.delete(_uid, documentId);
    if (!_disposed) await refresh();
  }

  @override
  void dispose() {
    _disposed = true;
    _request++;
    _debounce?.cancel();
    super.dispose();
  }
}
