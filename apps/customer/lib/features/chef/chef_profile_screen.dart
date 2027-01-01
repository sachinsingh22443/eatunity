import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../cart/cart.dart';
import '../dish/dish_screen.dart';
import '../my_plan/day_view_screen.dart';
import '../plans/plan_ui.dart';
import 'chef_provider.dart';
import 'chefs_screen.dart';

const _weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
const _slots = {'Breakfast': '🌅', 'Lunch': '☀️', 'Dinner': '🌙'};

class ChefProfileScreen extends ConsumerStatefulWidget {
  const ChefProfileScreen({super.key, required this.chefId});
  final String chefId;

  @override
  ConsumerState<ChefProfileScreen> createState() => _ChefProfileScreenState();
}

class _ChefProfileScreenState extends ConsumerState<ChefProfileScreen> {
  int day = 0;

  Widget heading(String text) => Padding(
        padding: const EdgeInsets.fromLTRB(4, 24, 4, 12),
        child: Text(text,
            style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w800, color: ink)),
      );

  Widget dishCard(Map dish) => GestureDetector(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => DishScreen(dishId: '${dish['id']}')),
        ),
        child: Container(
          margin: const EdgeInsets.only(bottom: 14),
          padding: const EdgeInsets.all(12),
          decoration: premiumCard(),
          child: Row(children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Photo(name: '${dish['name']}', height: 92, width: 92),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Icon(Icons.circle,
                    size: 12, color: dish['isVeg'] == true ? Colors.green : Colors.red),
                const SizedBox(height: 4),
                Text('${dish['name']}',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                const SizedBox(height: 6),
                Text('₹${dish['price']}',
                    style: const TextStyle(
                        color: orange, fontSize: 18, fontWeight: FontWeight.w800)),
              ]),
            ),
            const CircleAvatar(
              backgroundColor: Color(0xFFFFE3D3),
              child: Icon(Icons.arrow_forward_rounded, color: orange),
            ),
          ]),
        ),
      );

  Widget datePill(Map entry, int index) {
    final date = DateTime.parse('${entry['date']}');
    final on = day == index;
    final color = on ? Colors.white : ink;

    return GestureDetector(
      onTap: () => setState(() => day = index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        width: 62,
        margin: const EdgeInsets.only(right: 10, bottom: 6),
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: premiumCard(on ? purples : null),
        child: Column(children: [
          Text(index == 0 ? 'Today' : _weekdays[date.weekday - 1],
              style: TextStyle(color: color, fontSize: 12)),
          Text('${date.day}',
              style: TextStyle(color: color, fontSize: 20, fontWeight: FontWeight.w800)),
        ]),
      ),
    );
  }

  Widget badge(IconData icon, String text) => Expanded(
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 4),
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: premiumCard(),
          child: Column(children: [
            Icon(icon, color: orange),
            const SizedBox(height: 6),
            Text(text,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
          ]),
        ),
      );

  Widget page(Map chef) {
    final menu = (chef['menu'] as List).cast<Map>();
    final items = (menu[day]['items'] as List).cast<Map>();
    final dishes = (chef['dishes'] as List).cast<Map>();

    return CustomScrollView(slivers: [
      SliverAppBar(
        expandedHeight: 260,
        pinned: true,
        backgroundColor: purples.first,
        foregroundColor: Colors.white,
        flexibleSpace: FlexibleSpaceBar(
          title: Text('${chef['name']}',
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
          background: Stack(fit: StackFit.expand, children: [
            Photo(name: '${chef['name']}', height: 300),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.transparent, Color(0xDD2A0845)],
                ),
              ),
            ),
          ]),
        ),
      ),
      SliverPadding(
        padding: const EdgeInsets.all(16),
        sliver: SliverList.list(children: [
          Row(children: [
            badge(Icons.verified_rounded, 'Verified\nby EatUnity'),
            badge(Icons.restaurant_menu_rounded, '${chef['cuisine']}'),
            badge(Icons.lunch_dining_rounded, '${dishes.length}\ndishes'),
          ]),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: premiumCard(),
            child: Row(children: [
              const Icon(Icons.location_on_rounded, color: orange),
              const SizedBox(width: 10),
              Expanded(child: Text('Delivers to ${chef['areas']}')),
            ]),
          ),
          heading('Weekly menu'),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(children: [
              for (final (i, entry) in menu.indexed) datePill(entry, i),
            ]),
          ),
          if (day > 0)
            const Text('👀 View only. Orders are taken for today’s menu.',
                style: TextStyle(color: Colors.black45, fontSize: 12)),
          for (final slot in _slots.entries) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 16, 4, 10),
              child: Text('${slot.value} ${slot.key}',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
            ),
            if (!items.any((d) => d['slot'] == slot.key))
              const Text('Nothing planned.', style: TextStyle(color: Colors.black45)),
            for (final dish in items.where((d) => d['slot'] == slot.key)) dishCard(dish),
          ],
          heading('All dishes'),
          for (final dish in dishes) dishCard(dish),
          heading('Reviews'),
          const Text('No reviews yet.', style: TextStyle(color: Colors.black45)),
        ]),
      ),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final chef = ref.watch(chefProvider(widget.chefId));

    return Scaffold(
      backgroundColor: cream,
      bottomNavigationBar: const CartBar(),
      body: chef.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, __) => Center(
          child: TextButton(
            onPressed: () => ref.invalidate(chefProvider(widget.chefId)),
            child: const Text('Could not load. Tap to retry.'),
          ),
        ),
        data: page,
      ),
    );
  }
}