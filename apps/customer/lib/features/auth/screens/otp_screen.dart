import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../home/home_screen.dart';
import '../providers/auth_provider.dart';
import '../styles/login_screen.styles.dart';

class OtpScreen extends ConsumerStatefulWidget {
  const OtpScreen({super.key, required this.target, required this.password});
  final String target;
  final String password;

  @override
  ConsumerState<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends ConsumerState<OtpScreen> {
  final code = TextEditingController();
  bool verified = false;

  @override
  void dispose() {
    code.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    final auth = ref.read(authProvider.notifier);
    String? error;

    // OTP ek hi baar chalta hai, verify ho chuka ho to sirf login dobara
    if (!verified) {
      error = await auth.verifyOtp(widget.target, code.text.trim());
      verified = error == null;
    }
    if (verified) error = await auth.login(widget.target, widget.password);
    if (!mounted) return;

    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error)));
      return;
    }
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const HomeScreen()),
      (_) => false,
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
          const Text('Verify OTP', style: LoginStyles.title),
          Text('OTP sent to ${widget.target}'),
          const SizedBox(height: 20),
          TextField(
            controller: code,
            maxLength: 6,
            keyboardType: TextInputType.number,
            decoration: LoginStyles.input('6-digit OTP', Icons.pin_outlined),
          ),
          FilledButton(
            style: LoginStyles.button,
            onPressed: loading ? null : submit,
            child: Text(loading ? 'Please wait...' : 'Verify'),
          ),
        ],
      ),
    );
  }
}