import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_shared/flutter_shared.dart';
import '../cart/cart.dart';
import '../cart/checkout_screen.dart';
import '../chef/chefs_screen.dart';
import '../my_plan/day_view_screen.dart';

final dishProvider = FutureProvider.autoDispose.family<Map, String>(
    (ref, id) async => (await api.get('/dishes/$id')).data as Map);

class DishScreen extends ConsumerStatefulWidget {
  const DishScreen({super.key, required this.dishId});
  final String dishId;

  @override
  ConsumerState<DishScreen> createState() => _DishScreenState();
}

class _DishScreenState extends ConsumerState<DishScreen> {
  int qty = 1;

  Widget fact(String label, dynamic value, String unit) => Expanded(
        child: Column(children: [
          Text(value == null ? '—' : '$value$unit',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
          Text(label, style: const TextStyle(color: Colors.black45, fontSize: 12)),
        ]),
      );

  Widget step(IconData icon, VoidCallback? onTap) => IconButton.filledTonal(
        onPressed: onTap,
        icon: Icon(icon),
        style: IconButton.styleFrom(
            backgroundColor: const Color(0xFFFFE3D3), foregroundColor: orange),
      );

  @override
  Widget build(BuildContext context) {
    final dish = ref.watch(dishProvider(widget.dishId));
    final data = dish.value;
    final slot = data?['todaySlot'] as String?;
    final left = (data?['specialLeft'] ?? 0) as int;
    final orderable = slot != null || left > 0;
    final when = slot != null ? 'Today $slot' : 'Tomorrow';
    final max = slot != null ? 10 : left;
    final key = '${widget.dishId}-$when';
    final inCart = ref.watch(cartProvider)[key]?.qty ?? 0;
    final canAdd = max - inCart;

    CartItem item([int count = 1]) => CartItem(
        '${data!['name']}', '${data['chefName']}', when, data['price'] as int, max, count);

    void add() {
      if (canAdd <= 0) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Maximum quantity reached.')));
        return;
      }
      ref.read(cartProvider.notifier).change(key, qty.clamp(1, canAdd), item());
      setState(() => qty = 1);
    }

    void orderNow() => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) =>
                CheckoutScreen(buyNow: MapEntry(key, item(qty.clamp(1, max)))),
          ),
        );

    return Scaffold(
      backgroundColor: const Color(0xFFFFF8F5),
      appBar: AppBar(backgroundColor: const Color(0xFFFFF8F5)),
      bottomNavigationBar: const CartBar(),
      body: dish.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, __) => Center(
          child: TextButton(
            onPressed: () => ref.invalidate(dishProvider(widget.dishId)),
            child: const Text('Could not load. Tap to retry.'),
          ),
        ),
        data: (d) => ListView(padding: const EdgeInsets.all(18), children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(26),
            child: Photo(name: '${d['name']}', height: 240),
          ),
          const SizedBox(height: 16),
          Text(d['isVeg'] == true ? '🟢 Vegetarian' : '🔴 Non-vegetarian'),
          Text('${d['name']}',
              style: const TextStyle(fontSize: 27, fontWeight: FontWeight.w800)),
          Text('Made by ${d['chefName']}', style: const TextStyle(color: Colors.black54)),
          Text('₹${d['price']}',
              style: const TextStyle(
                  fontSize: 24, fontWeight: FontWeight.w800, color: orange)),
          if (d['description'] != null) Text('${d['description']}'),
          if (left > 0 && slot == null) Text('$left plates left for tomorrow'),
          const SizedBox(height: 16),
          if (!orderable)
            Container(
              padding: const EdgeInsets.all(18),
              decoration: premiumCard(),
              child: const Text('Not available to order right now. View only.',
                  textAlign: TextAlign.center),
            )
          else
            Container(
              padding: const EdgeInsets.all(16),
              decoration: premiumCard(),
              child: Column(children: [
                Row(children: [
                  const Expanded(
                    child: Text('Quantity',
                        style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
                  ),
                  step(Icons.remove, qty > 1 ? () => setState(() => qty--) : null),
                  SizedBox(
                    width: 44,
                    child: Text('$qty',
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
                  ),
                  step(Icons.add, qty < canAdd ? () => setState(() => qty++) : null),
                ]),
                const SizedBox(height: 6),
                Text(
                  '$when · Total ₹${(d['price'] as int) * qty}'
                  '${inCart > 0 ? ' · In your cart: $inCart' : ''}',
                  style: const TextStyle(color: Colors.black54),
                ),
                const SizedBox(height: 14),
                Row(children: [
                  Expanded(
                    child: OutlinedButton(
                      style:
                          OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(52)),
                      onPressed: add,
                      child: const Text('Add to Cart'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                          backgroundColor: orange,
                          minimumSize: const Size.fromHeight(52)),
                      onPressed: orderNow,
                      child: const Text('Order Now'),
                    ),
                  ),
                ]),
              ]),
            ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: premiumCard(),
            child: Column(children: [
              const Text('Nutrition Facts', style: TextStyle(fontWeight: FontWeight.w800)),
              const SizedBox(height: 12),
              Row(children: [
                fact('Calories', d['calories'], ''),
                fact('Protein', d['protein'], 'g'),
                fact('Carbs', d['carbs'], 'g'),
                fact('Fats', d['fats'], 'g'),
              ]),
            ]),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: premiumCard(),
            child: Text('Allergens: ${d['allergens'] ?? 'Not provided for this dish.'}'),
          ),
        ]),
      ),
    );
  }
}