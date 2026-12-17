import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_svg/flutter_svg.dart';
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
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const Text(
              'Login or create an Account',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 60),
            const Text(
              'Welcome\nTOTAL-X',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Color(0xFF0B5F95),
              ),
            ),
            const SizedBox(height: 40),
            SvgPicture.asset(
              'assets/images/OBJECTS.svg',
              height: 220,
              fit: BoxFit.contain,
            ),
            const SizedBox(height: 40),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 36),
              child: Semantics(
                label: 'Continue With Google',
                button: true,
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.black,
                    minimumSize: const Size.fromHeight(50),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    padding: EdgeInsets.zero,
                  ),
                  onPressed: auth.loading
                      ? null
                      : () async {
                          final messenger = ScaffoldMessenger.of(context);
                          final error = await auth.signIn();
                          if (error != null) {
                            messenger.showSnackBar(
                              SnackBar(content: Text(error)),
                            );
                          }
                        },
                  child: auth.loading
                      ? const SizedBox(
                          height: 24,
                          width: 24,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : SvgPicture.asset(
                          'assets/images/google_sign_in.svg',
                          width: 177,
                          height: 24,
                          fit: BoxFit.contain,
                        ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 36),
              child: RichText(
                textAlign: TextAlign.left,
                text: TextSpan(
                  style: const TextStyle(
                    fontSize: 12,
                    height: 1.5,
                    color: Colors.grey,
                  ),
                  children: [
                    const TextSpan(text: "By Continuing, I agree to TotalX's "),
                    TextSpan(
                      text: 'Terms and condition',
                      style: const TextStyle(
                        color: Color(0xFF1782FF),
                        decoration: TextDecoration.underline,
                      ),
                      recognizer: TapGestureRecognizer()
                        ..onTap = () => showDialog<void>(
                          context: context,
                          builder: (_) => AlertDialog(
                            title: const Text('Terms and condition'),
                            content: const Text(
                              'Terms and condition details will be available here.',
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(context),
                                child: const Text('Close'),
                              ),
                            ],
                          ),
                        ),
                    ),
                    const TextSpan(text: '\n'),
                    TextSpan(
                      text: 'privacy policy',
                      style: const TextStyle(
                        color: Color(0xFF1782FF),
                        decoration: TextDecoration.underline,
                      ),
                      recognizer: TapGestureRecognizer()
                        ..onTap = () => showDialog<void>(
                          context: context,
                          builder: (_) => AlertDialog(
                            title: const Text('Privacy policy'),
                            content: const Text(
                              'Privacy policy details will be available here.',
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(context),
                                child: const Text('Close'),
                              ),
                            ],
                          ),
                        ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
