import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../cart/cart.dart';
import '../my_plan/my_plan_screen.dart';
import '../orders/orders_screen.dart';
import 'providers/home_provider.dart';
import 'widgets/home_header.dart';
import 'widgets/home_sections.dart';
import 'widgets/plan_banner.dart';
import 'widgets/profile_tab.dart';

const _orange = Color(0xFFFF6B2C);

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  int tab = 0;

  Future<void> refresh() async {
    ref.invalidate(chefsProvider);
    ref.invalidate(specialsProvider);
  }

  Widget page() {
    if (tab == 0) {
      return RefreshIndicator(
        onRefresh: refresh,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          children: const [
            HomeHeader(),
            SizedBox(height: 22),
            PlanBanner(),
            HomeSections(),
          ],
        ),
      );
    }
    if (tab == 2) return const MyPlanScreen();
    if (tab == 3) return const OrdersScreen();
    if (tab == 4) return const ProfileTab();
    return const Center(child: Text('Coming Soon'));
  }

  NavigationDestination item(IconData icon, IconData selected, String label) =>
      NavigationDestination(
        icon: Icon(icon),
        selectedIcon: Icon(selected, color: _orange),
        label: label,
      );

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: const Color(0xFFFFF8F5),
        body: SafeArea(child: page()),
        bottomNavigationBar: Column(mainAxisSize: MainAxisSize.min, children: [
          // Cart mein item ho to Home par View Cart patti
          if (tab == 0)
            MediaQuery.removePadding(
              context: context,
              removeBottom: true,
              child: const CartBar(),
            ),
          NavigationBar(
            backgroundColor: Colors.white,
            indicatorColor: const Color(0xFFFFE3D3),
            selectedIndex: tab,
            onDestinationSelected: (value) => setState(() => tab = value),
            destinations: [
              item(Icons.home_outlined, Icons.home, 'Home'),
              item(Icons.auto_awesome_outlined, Icons.auto_awesome, 'Specials'),
              item(Icons.calendar_month_outlined, Icons.calendar_month, 'My Plan'),
              item(Icons.shopping_bag_outlined, Icons.shopping_bag, 'Orders'),
              item(Icons.person_outline, Icons.person, 'Profile'),
            ],
          ),
        ]),
      );
}