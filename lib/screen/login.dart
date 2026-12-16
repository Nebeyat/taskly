import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:taskly/theme/theme.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _gmailController = TextEditingController();
  final GoogleSignIn _googleSignIn = GoogleSignIn(
    scopes: ['email', 'profile'],
  );

  bool _isChecking = false;

  @override
  void dispose() {
    _gmailController.dispose();
    super.dispose();
  }

  bool _isValidGmail(String value) {
    return RegExp(r'^[^@\s]+@gmail\.com$', caseSensitive: false)
        .hasMatch(value.trim());
  }

  void _openHome(String email) {
    if (!mounted) return;
    Navigator.of(context).pushReplacementNamed(
      '/tasks',
      arguments: email.trim().toLowerCase(),
    );
  }

  Future<void> _onContinueWithGoogle() async {
    if (_isChecking) return;

    final typedEmail = _gmailController.text.trim();
    if (typedEmail.isNotEmpty) {
      if (_formKey.currentState?.validate() ?? false) {
        setState(() => _isChecking = true);
        await Future<void>.delayed(const Duration(milliseconds: 300));
        if (!mounted) return;
        setState(() => _isChecking = false);
        _openHome(typedEmail);
      }
      return;
    }

    // Open the real Google Account picker from the user's device/browser
    setState(() => _isChecking = true);
    try {
      final GoogleSignInAccount? account = await _googleSignIn.signIn();
      if (!mounted) return;
      setState(() => _isChecking = false);

      if (account != null) {
        _openHome(account.email);
      }
    } catch (_) {
      if (!mounted) return;
      setState(() => _isChecking = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Google OAuth Client ID is not configured yet. Enter your @gmail.com above to continue.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.surfaceWhite,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 84,
                    height: 84,
                    decoration: BoxDecoration(
                      color: AppTheme.primaryIndigo,
                      borderRadius: BorderRadius.circular(22),
                    ),
                    child: const Icon(
                      Icons.check_rounded,
                      size: 48,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 28),
                  const Text(
                    'Welcome to Taskly',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppTheme.headingNavy,
                      fontWeight: FontWeight.w800,
                      fontSize: 28,
                      letterSpacing: -0.4,
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Plan, schedule and track your tasks',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppTheme.mutedSlate,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 36),
                  TextFormField(
                    controller: _gmailController,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.done,
                    onFieldSubmitted: (_) => _onContinueWithGoogle(),
                    validator: (value) {
                      final v = value?.trim() ?? '';
                      if (v.isEmpty) return null;
                      if (!_isValidGmail(v)) {
                        return 'Please enter a valid @gmail.com address';
                      }
                      return null;
                    },
                    decoration: InputDecoration(
                      labelText: 'Gmail address (optional if using Google popup)',
                      hintText: 'yourname@gmail.com',
                      prefixIcon: const Icon(
                        Icons.mail_outline_rounded,
                        color: AppTheme.mutedSlate,
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 15,
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(
                          color: AppTheme.inputBorder,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(
                          color: AppTheme.primaryIndigo,
                          width: 1.5,
                        ),
                      ),
                      errorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(
                          color: AppTheme.accentRose,
                        ),
                      ),
                      focusedErrorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(
                          color: AppTheme.accentRose,
                          width: 1.5,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: OutlinedButton(
                      onPressed: _isChecking ? null : _onContinueWithGoogle,
                      style: OutlinedButton.styleFrom(
                        backgroundColor: AppTheme.surfaceWhite,
                        foregroundColor: AppTheme.headingNavy,
                        side: const BorderSide(
                          color: AppTheme.inputBorder,
                          width: 1.2,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: _isChecking
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text(
                              'Continue with Google',
                              style: TextStyle(
                                color: AppTheme.headingNavy,
                                fontWeight: FontWeight.w600,
                                fontSize: 15,
                              ),
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}