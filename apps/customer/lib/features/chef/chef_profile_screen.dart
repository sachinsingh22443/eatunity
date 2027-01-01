import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../cart/cart.dart';
import '../dish/dish_screen.dart';
import '../my_plan/day_view_screen.dart';
import 'chef_provider.dart';
import 'chefs_screen.dart';

class ChefProfileScreen extends ConsumerStatefulWidget {
  const ChefProfileScreen({super.key, required this.chefId});
  final String chefId;

  @override
  ConsumerState<ChefProfileScreen> createState() => _ChefProfileScreenState();
}

class _ChefProfileScreenState extends ConsumerState<ChefProfileScreen> {
  int day = 0;

  static const weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  Widget heading(String text) => Padding(
        padding: const EdgeInsets.fromLTRB(4, 22, 4, 12),
        child: Text(text, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
      );

  void openDish(Map dish) => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => DishScreen(dishId: '${dish['id']}')),
      );

  Widget dishTile(Map dish) => Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(12),
        decoration: premiumCard(),
        child: Row(children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: Photo(name: '${dish['name']}', height: 80, width: 80),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Icon(Icons.circle,
                    size: 11, color: dish['isVeg'] == true ? Colors.green : Colors.red),
                const SizedBox(width: 6),
                Expanded(
                  child: Text('${dish['name']}',
                      style: const TextStyle(fontWeight: FontWeight.w800)),
                ),
              ]),
              const SizedBox(height: 6),
              Text('₹${dish['price']}',
                  style: const TextStyle(
                      color: orange, fontSize: 17, fontWeight: FontWeight.w800)),
            ]),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: orange),
            onPressed: () => openDish(dish),
            child: const Text('View'),
          ),
        ]),
      );

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: const Color(0xFFFFF8F5),
        appBar: AppBar(backgroundColor: const Color(0xFFFFF8F5)),
        bottomNavigationBar: const CartBar(),
        body: ref.watch(chefProvider(widget.chefId)).when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, __) => Center(
            child: TextButton(
              onPressed: () => ref.invalidate(chefProvider(widget.chefId)),
              child: const Text('Could not load. Tap to retry.'),
            ),
          ),
          data: (chef) {
            final menu = (chef['menu'] as List).cast<Map>();
            final items = (menu[day]['items'] as List).cast<Map>();

            return ListView(padding: const EdgeInsets.all(16), children: [
              Container(
                clipBehavior: Clip.antiAlias,
                decoration: premiumCard(purples),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Photo(name: '${chef['name']}', height: 180),
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('${chef['name']}',
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 26,
                              fontWeight: FontWeight.w800)),
                      Text('${chef['cuisine']}',
                          style: const TextStyle(color: Color(0xFFFFC38F))),
                      const SizedBox(height: 10),
                      const Text('✅ Verified by EatUnity',
                          style: TextStyle(color: Colors.white)),
                      Text('📍 Delivers to ${chef['areas']}',
                          style: const TextStyle(color: Colors.white70)),
                    ]),
                  ),
                ]),
              ),
              heading('Reviews'),
              const Text('No reviews yet.', style: TextStyle(color: Colors.black45)),
              heading('Weekly menu'),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(children: [
                  for (var i = 0; i < menu.length; i++)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(i == 0
                            ? 'Today'
                            : '${weekdays[DateTime.parse('${menu[i]['date']}').weekday - 1]} '
                                '${DateTime.parse('${menu[i]['date']}').day}'),
                        selected: day == i,
                        selectedColor: const Color(0xFFFFE3D3),
                        onSelected: (_) => setState(() => day = i),
                      ),
                    ),
                ]),
              ),
              if (day > 0)
                const Text('View only. Orders are taken for today’s menu.',
                    style: TextStyle(color: Colors.black45, fontSize: 12)),
              for (final slot in ['Breakfast', 'Lunch', 'Dinner']) ...[
                Padding(
                  padding: const EdgeInsets.fromLTRB(4, 14, 4, 8),
                  child: Text(slot, style: const TextStyle(fontWeight: FontWeight.w800)),
                ),
                if (!items.any((d) => d['slot'] == slot)) const Text('Nothing planned.'),
                for (final dish in items.where((d) => d['slot'] == slot)) dishTile(dish),
              ],
              heading('All dishes'),
              for (final dish in chef['dishes'] as List) dishTile(dish as Map),
            ]);
          },
        ),
      );
}