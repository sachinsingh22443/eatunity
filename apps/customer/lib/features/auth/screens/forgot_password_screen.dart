import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/auth_provider.dart';
import '../styles/login_screen.styles.dart';

class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  ConsumerState<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final target = TextEditingController();
  final code = TextEditingController();
  final password = TextEditingController();
  bool otpSent = false;

  @override
  void dispose() {
    target.dispose();
    code.dispose();
    password.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    final auth = ref.read(authProvider.notifier);
    final id = target.text.trim();
    final error = otpSent
        ? await auth.resetPassword(id, code.text.trim(), password.text)
        : await auth.forgotPassword(id);
    if (!mounted) return;

    final messenger = ScaffoldMessenger.of(context);
    if (error != null) {
      messenger.showSnackBar(SnackBar(content: Text(error)));
    } else if (!otpSent) {
      setState(() => otpSent = true);
    } else {
      messenger.showSnackBar(
          const SnackBar(content: Text('Password changed. Please log in.')));
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final loading = ref.watch(authProvider);

    return Scaffold(
      backgroundColor: LoginStyles.background,
      appBar: AppBar(backgroundColor: LoginStyles.background),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text('Reset Password', style: LoginStyles.title),
          const SizedBox(height: 20),
          TextField(
            controller: target,
            enabled: !otpSent,
            decoration: LoginStyles.input('Phone number or email', Icons.person_outline),
          ),
          if (otpSent) ...[
            const SizedBox(height: 14),
            TextField(
              controller: code,
              keyboardType: TextInputType.number,
              decoration: LoginStyles.input('6-digit OTP', Icons.pin_outlined),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: password,
              obscureText: true,
              decoration: LoginStyles.input('New password', Icons.lock_outline),
            ),
          ],
          const SizedBox(height: 20),
          FilledButton(
            style: LoginStyles.button,
            onPressed: loading ? null : submit,
            child: Text(loading ? 'Please wait...' : (otpSent ? 'Change Password' : 'Send OTP')),
          ),
        ],
      ),
    );
  }
}