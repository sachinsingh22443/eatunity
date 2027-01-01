import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../cart/cart.dart';
import '../../chef/chefs_screen.dart';
import '../../dish/dish_screen.dart';
import '../../my_plan/day_view_screen.dart';
import '../providers/home_provider.dart';

class HomeSections extends ConsumerWidget {
  const HomeSections({super.key});

  Widget title(String text, [VoidCallback? seeAll]) => Padding(
        padding: const EdgeInsets.only(top: 24, bottom: 12),
        child: Row(children: [
          Expanded(
            child: Text(text,
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
          ),
          if (seeAll != null) TextButton(onPressed: seeAll, child: const Text('See All ›')),
        ]),
      );

  Widget row(AsyncValue<List<dynamic>> data, Widget Function(Map) card) => data.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, __) => const Text('Could not load. Pull down to retry.'),
        data: (items) => items.isEmpty
            ? const Text('Nothing available within 10 km. Check your delivery location.')
            : SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                clipBehavior: Clip.none,
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  for (final item in items)
                    Container(
                      width: 230,
                      margin: const EdgeInsets.only(right: 14),
                      child: card(item as Map),
                    ),
                ]),
              ),
      );

  Widget addButton(Map dish) => Consumer(builder: (context, ref, _) {
        final key = '${dish['dishId']}-Tomorrow';
        final qty = ref.watch(cartProvider)[key]?.qty ?? 0;
        final left = dish['left'] as int;
        final cart = ref.read(cartProvider.notifier);
        final item = CartItem(
            '${dish['name']}', '${dish['chef']}', 'Tomorrow', dish['price'] as int, left);

        if (qty == 0) {
          return FilledButton(
            style: FilledButton.styleFrom(
                backgroundColor: orange, minimumSize: const Size.fromHeight(42)),
            onPressed: left > 0 ? () => cart.change(key, 1, item) : null,
            child: Text(left > 0 ? '+ Add' : 'Sold Out'),
          );
        }
        return Container(
          decoration: BoxDecoration(
            color: const Color(0xFF3B0A63),
            borderRadius: BorderRadius.circular(30),
          ),
          child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            IconButton(
              color: Colors.white,
              onPressed: () => cart.change(key, -1),
              icon: const Icon(Icons.remove),
            ),
            Text('$qty',
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
            IconButton(
              color: Colors.white,
              disabledColor: Colors.white38,
              onPressed: qty < left ? () => cart.change(key, 1) : null,
              icon: const Icon(Icons.add),
            ),
          ]),
        );
      });

  Widget special(BuildContext context, Map dish) => Container(
        clipBehavior: Clip.antiAlias,
        decoration: premiumCard(),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // Photo ya naam par tap karne se dish details
          GestureDetector(
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => DishScreen(dishId: '${dish['dishId']}')),
            ),
            child: Photo(name: '${dish['name']}', height: 120),
          ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('${dish['name']}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w800)),
              Text('by ${dish['chef']}', style: const TextStyle(color: Colors.black54)),
              Text('₹${dish['price']} · ${dish['left']} left',
                  style: const TextStyle(color: orange, fontWeight: FontWeight.w800)),
              const SizedBox(height: 8),
              SizedBox(width: double.infinity, child: addButton(dish)),
            ]),
          ),
        ]),
      );

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        title(
          'Verified Chefs',
          () => Navigator.push(
              context, MaterialPageRoute(builder: (_) => const ChefsScreen())),
        ),
        row(ref.watch(chefsProvider), (chef) => ChefCard(chef: chef)),
        title('Tomorrow Specials'),
        row(ref.watch(specialsProvider), (dish) => special(context, dish)),
      ]);
}