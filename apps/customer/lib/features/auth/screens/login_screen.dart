import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../home/home_screen.dart';
import '../providers/auth_provider.dart';
import '../styles/login_screen.styles.dart';
import 'signup_screen.dart';
import 'forgot_password_screen.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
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
    final error = await ref.read(authProvider.notifier).login(target.text.trim(), password.text);
    if (!mounted) return;
    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error)));
      return;
    }
    Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const HomeScreen()));
  }

  void openSignup() {
    Navigator.push(context, MaterialPageRoute(builder: (_) => const SignupScreen()));
  }

  @override
  Widget build(BuildContext context) {
    final loading = ref.watch(authProvider);

    return Scaffold(
      backgroundColor: LoginStyles.background,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: LoginStyles.card,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text('Welcome Back!', style: LoginStyles.title),
                  const Text('Login to continue your journey'),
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
                    decoration: LoginStyles.input('Password', Icons.lock_outline),
                  ),

                  Align(
  alignment: Alignment.centerRight,
  child: TextButton(
    onPressed: () => Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const ForgotPasswordScreen()),
    ),
    child: const Text('Forgot Password?'),
  ),
),
                  const SizedBox(height: 20),
                  FilledButton(
                    style: LoginStyles.button,
                    onPressed: loading ? null : submit,
                    child: Text(loading ? 'Please wait...' : 'Login'),
                  ),
                  TextButton(
                    onPressed: loading ? null : openSignup,
                    child: const Text('New here? Sign Up'),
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