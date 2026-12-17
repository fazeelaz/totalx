import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'controllers/auth_controller.dart';
import 'firebase_options.dart';
import 'views/home_view.dart';
import 'views/login_view.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key, this.authStateChanges});

  final Stream<User?>? authStateChanges;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => AuthController(),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'TOTAL-X',
        theme: ThemeData(
          colorSchemeSeed: const Color(0xFF1782FF),
          scaffoldBackgroundColor: const Color(0xFFEBEBEB),
        ),
        home: StreamBuilder<User?>(
          stream: authStateChanges ?? FirebaseAuth.instance.authStateChanges(),
          builder: (_, snap) {
            if (snap.connectionState == ConnectionState.waiting) {
              return const Scaffold(
                body: Center(child: CircularProgressIndicator()),
              );
            }

            return snap.hasData ? const HomeView() : const LoginView();
          },
        ),
      ),
    );
  }
}
