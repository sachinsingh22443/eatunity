import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/auth_provider.dart';
import '../styles/login_screen.styles.dart';
import 'otp_screen.dart';

class SignupScreen extends ConsumerStatefulWidget {
  const SignupScreen({super.key});

  @override
  ConsumerState<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends ConsumerState<SignupScreen> {
  final target = TextEditingController();
  final password = TextEditingController();
  bool usePhone = true;

  @override
  void dispose() {
    target.dispose();
    password.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    final id = target.text.trim();
    final error = await ref.read(authProvider.notifier).register(id, password.text);
    if (!mounted) return;
    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error)));
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => OtpScreen(target: id, password: password.text)),
    );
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
          const Text('Join EatUnity', style: LoginStyles.title),
          const Text('Create your account to get started'),
          const SizedBox(height: 20),
          SegmentedButton<bool>(
            segments: const [
              ButtonSegment(value: true, label: Text('Phone')),
              ButtonSegment(value: false, label: Text('Email')),
            ],
            selected: {usePhone},
            onSelectionChanged: (value) => setState(() {
              usePhone = value.first;
              target.clear();
            }),
          ),
          const SizedBox(height: 16),
          TextField(
            key: ValueKey(usePhone),
            controller: target,
            keyboardType: usePhone ? TextInputType.phone : TextInputType.emailAddress,
            decoration: usePhone
                ? LoginStyles.input('Phone Number', Icons.smartphone)
                : LoginStyles.input('Email', Icons.mail_outline),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: password,
            obscureText: true,
            decoration: LoginStyles.input('Password (min 8 characters)', Icons.lock_outline),
          ),
          const SizedBox(height: 20),
          FilledButton(
            style: LoginStyles.button,
            onPressed: loading ? null : submit,
            child: Text(loading ? 'Please wait...' : 'Create Account'),
          ),
        ],
      ),
    );
  }
}