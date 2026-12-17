import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthService {
  static const _serverClientId =
      '734600244068-i9a4ag5qbn9kqc8r0sa2bpd329qtj9rs.apps.googleusercontent.com';

  final _google = GoogleSignIn.instance;
  Future<void>? _init;

  Future<void> signInWithGoogle() async {
    await (_init ??= _google.initialize(serverClientId: _serverClientId));
    final account = await _google.authenticate();
    final credential = GoogleAuthProvider.credential(
      idToken: account.authentication.idToken,
    );
    await FirebaseAuth.instance.signInWithCredential(credential);
  }

  Future<void> signOut() async {
    await (_init ??= _google.initialize());
    await _google.signOut();
    await FirebaseAuth.instance.signOut();
  }
}
