import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';
import '../controllers/auth_controller.dart';

class LoginView extends StatelessWidget {
  const LoginView({super.key});

  Future<void> _showAccountChooser(
    BuildContext context,
    AuthController auth,
  ) async {
    final messenger = ScaffoldMessenger.of(context);

    await showDialog<void>(
      context: context,
      barrierColor: const Color(0xCC000000),
      builder: (dialogContext) => Dialog(
        insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
        backgroundColor: const Color(0xFF1782FF),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        clipBehavior: Clip.antiAlias,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
                color: const Color(0xFF1782FF),
              ),
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 10),
                child: Material(
                  color: Colors.white,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(24),
                    topRight: Radius.circular(24),
                    bottomLeft: Radius.circular(24),
                    bottomRight: Radius.circular(24),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const SizedBox(height: 18),
                      const Text(
                        'Choose An Account',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 8,
                          ),
                          leading: const CircleAvatar(
                            radius: 26,
                            backgroundColor: Color(0xFFE8F1FB),
                            child: Icon(
                              Icons.person_outline,
                              color: Color(0xFF1782FF),
                              size: 30,
                            ),
                          ),
                          title: const Text(
                            'Continue with Google',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          subtitle: const Text(
                            'Choose an account to continue',
                            style: TextStyle(color: Colors.grey),
                          ),
                          onTap: () async {
                            Navigator.of(dialogContext).pop();
                            final error = await auth.signIn();
                            if (error != null) {
                              messenger.showSnackBar(
                                SnackBar(content: Text(error)),
                              );
                            }
                          },
                        ),
                      ),
                      const Divider(height: 1, indent: 24, endIndent: 24),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 8,
                          ),
                          leading: const Icon(
                            Icons.person_add_alt_1_outlined,
                            size: 32,
                          ),
                          title: const Text(
                            'Add Another Account',
                            style: TextStyle(fontSize: 16),
                          ),
                          onTap: () async {
                            Navigator.of(dialogContext).pop();
                            final error = await auth.signIn();
                            if (error != null) {
                              messenger.showSnackBar(
                                SnackBar(content: Text(error)),
                              );
                            }
                          },
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Padding(
                        padding: EdgeInsets.fromLTRB(24, 8, 24, 24),
                        child: Text(
                          'Sign in securely with your Google account.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Color(0xFF626262),
                            fontSize: 13,
                            height: 1.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 10),
            ],
          ),
        ),
      ),
    );
  }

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
                      : () => _showAccountChooser(context, auth),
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
