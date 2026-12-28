import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/auth_provider.dart';
import '../styles/login_screen.styles.dart';
import '../widgets/auth_widgets.dart';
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
  bool hidden = true;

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

  void setMethod(bool phone) => setState(() {
        usePhone = phone;
        target.clear();
      });

  @override
  Widget build(BuildContext context) {
    final loading = ref.watch(authProvider);

    return AuthLayout(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(children: [
            AuthChoice(text: 'Login', selected: false, onTap: () => Navigator.pop(context)),
            AuthChoice(text: 'Sign Up', selected: true, onTap: () {}),
          ]),
          const SizedBox(height: 20),
          const Text('Join EatUnity', style: LoginStyles.title),
          const Text('Create your account to get started', style: LoginStyles.subtitle),
          const SizedBox(height: 16),
          Row(children: [
            AuthChoice(
              text: 'Phone',
              icon: Icons.smartphone,
              selected: usePhone,
              onTap: () => setMethod(true),
            ),
            AuthChoice(
              text: 'Email',
              icon: Icons.mail_outline,
              selected: !usePhone,
              onTap: () => setMethod(false),
            ),
          ]),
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
            obscureText: hidden,
            decoration:
                LoginStyles.input('Password (min 8 characters)', Icons.lock_outline).copyWith(
              suffixIcon: IconButton(
                icon: Icon(hidden ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                onPressed: () => setState(() => hidden = !hidden),
              ),
            ),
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