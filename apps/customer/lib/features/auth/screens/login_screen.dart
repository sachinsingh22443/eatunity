import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../home/home_screen.dart';
import '../providers/auth_provider.dart';
import '../styles/login_screen.styles.dart';
import '../widgets/auth_widgets.dart';
import 'forgot_password_screen.dart';
import 'signup_screen.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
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
    final error = await ref.read(authProvider.notifier).login(target.text.trim(), password.text);
    if (!mounted) return;
    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error)));
      return;
    }
    Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const HomeScreen()));
  }

  void open(Widget screen) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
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
            AuthChoice(text: 'Login', selected: true, onTap: () {}),
            AuthChoice(text: 'Sign Up', selected: false, onTap: () => open(const SignupScreen())),
          ]),
          const SizedBox(height: 20),
          const Text('Welcome Back!', style: LoginStyles.title),
          const Text('Login to continue your journey', style: LoginStyles.subtitle),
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
            decoration: LoginStyles.input('Password', Icons.lock_outline).copyWith(
              suffixIcon: IconButton(
                icon: Icon(hidden ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                onPressed: () => setState(() => hidden = !hidden),
              ),
            ),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () => open(const ForgotPasswordScreen()),
              child: const Text('Forgot Password?'),
            ),
          ),
          const SizedBox(height: 8),
          FilledButton(
            style: LoginStyles.button,
            onPressed: loading ? null : submit,
            child: Text(loading ? 'Please wait...' : 'Login'),
          ),
        ],
      ),
    );
  }
}