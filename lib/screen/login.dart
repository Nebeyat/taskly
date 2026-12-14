import 'package:flutter/material.dart';
import 'package:taskly/theme/theme.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _gmailController = TextEditingController();
  bool _isChecking = false;

  static const List<Map<String, String>> _savedGoogleAccounts = [
    {'name': 'Taskly User', 'email': 'taskly.user@gmail.com'},
    {'name': 'Work Account', 'email': 'work.taskly@gmail.com'},
  ];

  @override
  void dispose() {
    _gmailController.dispose();
    super.dispose();
  }

  bool _isValidGmail(String value) {
    final trimmed = value.trim();
    return RegExp(r'^[^@\s]+@gmail\.com$', caseSensitive: false)
        .hasMatch(trimmed);
  }

  Future<void> _verifyAndOpenHome(String email) async {
    setState(() => _isChecking = true);
    await Future<void>.delayed(const Duration(milliseconds: 500));
    if (!mounted) return;
    setState(() => _isChecking = false);

    Navigator.of(context).pushReplacementNamed(
      '/tasks',
      arguments: email.trim().toLowerCase(),
    );
  }

  Future<void> _onContinuePressed() async {
    if (_isChecking) return;

    final entered = _gmailController.text.trim();
    if (entered.isEmpty) {
      await _showAccountChooser();
      return;
    }

    if (_formKey.currentState?.validate() ?? false) {
      await _verifyAndOpenHome(entered);
    }
  }

  Future<void> _showAccountChooser() async {
    final chosenEmail = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: AppTheme.surfaceWhite,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Choose a Google account',
                style: TextStyle(
                  color: AppTheme.headingNavy,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'to continue to Taskly',
                style: TextStyle(color: AppTheme.mutedSlate, fontSize: 13),
              ),
              const SizedBox(height: 14),
              for (final account in _savedGoogleAccounts)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: CircleAvatar(
                    backgroundColor: AppTheme.primarySoftTint,
                    child: Text(
                      account['name']![0],
                      style: const TextStyle(
                        color: AppTheme.primaryIndigo,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  title: Text(
                    account['name']!,
                    style: const TextStyle(
                      color: AppTheme.headingNavy,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  subtitle: Text(account['email']!),
                  onTap: () => Navigator.of(context).pop(account['email']),
                ),
              const Divider(color: AppTheme.borderLight),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const CircleAvatar(
                  backgroundColor: Color(0xFFF1F5F9),
                  child: Icon(
                    Icons.person_add_alt_1_outlined,
                    color: AppTheme.headingNavy,
                    size: 20,
                  ),
                ),
                title: const Text(
                  'Use another Gmail account',
                  style: TextStyle(
                    color: AppTheme.headingNavy,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                onTap: () => Navigator.of(context).pop('__manual__'),
              ),
            ],
          ),
        ),
      ),
    );

    if (!mounted || chosenEmail == null) return;

    if (chosenEmail == '__manual__') {
      // Focus stays on screen so user can type their Gmail above
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter your @gmail.com address above.')),
      );
      return;
    }

    _gmailController.text = chosenEmail;
    await _verifyAndOpenHome(chosenEmail);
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
                    onFieldSubmitted: (_) => _onContinuePressed(),
                    validator: (value) {
                      final v = value?.trim() ?? '';
                      if (v.isEmpty) {
                        return 'Enter your Gmail or choose an account';
                      }
                      if (!_isValidGmail(v)) {
                        return 'Please enter a valid @gmail.com address';
                      }
                      return null;
                    },
                    decoration: InputDecoration(
                      labelText: 'Gmail address',
                      hintText: 'name@gmail.com',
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
                      onPressed: _isChecking ? null : _onContinuePressed,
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
                  const SizedBox(height: 10),
                  TextButton(
                    onPressed: _isChecking ? null : _showAccountChooser,
                    child: const Text(
                      'Choose a saved Google account',
                      style: TextStyle(
                        color: AppTheme.primaryIndigo,
                        fontWeight: FontWeight.w600,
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