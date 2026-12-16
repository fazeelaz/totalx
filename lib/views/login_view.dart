import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/auth_controller.dart';

class LoginView extends StatelessWidget {
  const LoginView({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthController>();
    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      body: SafeArea(
        child: ListView(padding: const EdgeInsets.all(20), children: [
          const Text('Login or create an Account',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
          const SizedBox(height: 60),
          const Text('Welcome\nTOTAL-X',
              textAlign: TextAlign.center,
              style: TextStyle(
                  fontSize: 28, fontWeight: FontWeight.bold, color: Color(0xFF0B5F95))),
          const SizedBox(height: 40),
          const Icon(Icons.shopping_bag_outlined, size: 180, color: Color(0xFF0B5F95)),
          const SizedBox(height: 40),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
                foregroundColor: Colors.black,
                minimumSize: const Size.fromHeight(50),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
            icon: const Text('G',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.blue)),
            label: Text(auth.loading ? 'Signing in…' : 'Continue With Google'),
            onPressed: auth.loading
                ? null
                : () async {
                    final messenger = ScaffoldMessenger.of(context);
                    final error = await auth.signIn();
                    if (error != null) {
                      messenger.showSnackBar(SnackBar(content: Text(error)));
                    }
                  },
          ),
          const SizedBox(height: 12),
          const Text("By Continuing, I agree to TotalX's Terms and condition & privacy policy",
              style: TextStyle(fontSize: 12, color: Colors.grey)),
        ]),
      ),
    );
  }
}
