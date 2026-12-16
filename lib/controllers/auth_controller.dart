import 'package:flutter/foundation.dart';
import '../services/auth_service.dart';

class AuthController extends ChangeNotifier {
  final _service = AuthService();
  bool loading = false;

  /// Returns an error message, or null on success.
  Future<String?> signIn() async {
    loading = true;
    notifyListeners();
    try {
      await _service.signInWithGoogle();
      return null;
    } catch (e) {
      debugPrint('Sign in failed: $e');
      return 'Sign in failed. Please try again.';
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<void> signOut() => _service.signOut();
}
