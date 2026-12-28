import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_shared/flutter_shared.dart';
import '../auth/providers/auth_provider.dart';
import '../auth/screens/login_screen.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('EatUnity'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await ref.read(authProvider.notifier).logout();
              if (!context.mounted) return;
              Navigator.pushAndRemoveUntil(context,
                  MaterialPageRoute(builder: (_) => const LoginScreen()), (_) => false);
            },
          ),
        ],
      ),
      body: Center(
        child: FutureBuilder(
          future: api.get('/auth/me'),
          builder: (context, snapshot) {
            if (snapshot.hasError) return const Text('Could not load profile.');
            if (!snapshot.hasData) return const CircularProgressIndicator();
            final user = snapshot.data!.data;
            return Text('Welcome ${user['phone'] ?? user['email']}');
          },
        ),
      ),
    );
  }
}