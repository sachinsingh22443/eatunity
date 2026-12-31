import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../address/address_screen.dart';
import '../../auth/providers/auth_provider.dart';
import '../../auth/screens/login_screen.dart';
import '../../my_plan/day_view_screen.dart';
import '../../my_plan/my_plan_provider.dart';
import '../../my_plan/wallet_screen.dart';

class ProfileTab extends ConsumerWidget {
  const ProfileTab({super.key});

  void open(BuildContext context, Widget screen) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final paise = ref.watch(myPlanProvider).value?['walletPaise'] as num?;

    return ListView(padding: const EdgeInsets.all(18), children: [
      const Text('Profile', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800)),
      const SizedBox(height: 16),
      Container(
        decoration: premiumCard(purples),
        child: Material(
          type: MaterialType.transparency,
          child: ListTile(
            contentPadding: const EdgeInsets.all(18),
            leading: const Icon(Icons.account_balance_wallet_rounded,
                color: Colors.white, size: 34),
            title: const Text('My Wallet', style: TextStyle(color: Colors.white70)),
            subtitle: Text(paise == null ? '...' : rupees(paise),
                style: const TextStyle(
                    color: Colors.white, fontSize: 26, fontWeight: FontWeight.w800)),
            trailing: const Icon(Icons.chevron_right_rounded, color: Colors.white),
            onTap: () => open(context, const WalletScreen()),
          ),
        ),
      ),
      const SizedBox(height: 16),
      Container(
        decoration: premiumCard(),
        child: Material(
          type: MaterialType.transparency,
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
            leading: const CircleAvatar(
              backgroundColor: Color(0xFFFFE3D3),
              child: Icon(Icons.location_on_rounded, color: orange),
            ),
            title: const Text('My Addresses',
                style: TextStyle(fontWeight: FontWeight.w700)),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => open(context, const AddressScreen()),
          ),
        ),
      ),
      const SizedBox(height: 24),
      OutlinedButton.icon(
        style: OutlinedButton.styleFrom(
            foregroundColor: Colors.red, minimumSize: const Size.fromHeight(52)),
        icon: const Icon(Icons.logout_rounded),
        label: const Text('Logout'),
        onPressed: () async {
          await ref.read(authProvider.notifier).logout();
          if (!context.mounted) return;
          Navigator.pushAndRemoveUntil(context,
              MaterialPageRoute(builder: (_) => const LoginScreen()), (_) => false);
        },
      ),
    ]);
  }
}