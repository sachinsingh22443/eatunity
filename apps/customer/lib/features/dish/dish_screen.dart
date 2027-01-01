import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_shared/flutter_shared.dart';
import '../cart/cart.dart';
import '../cart/checkout_screen.dart';
import '../chef/chefs_screen.dart';
import '../my_plan/day_view_screen.dart';
import '../plans/plan_ui.dart';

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

  Widget card(Widget child) => Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(18),
        decoration: premiumCard(),
        child: child,
      );

  Widget fact(String emoji, String label, dynamic value, String unit, Color color) =>
      Expanded(
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 4),
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(children: [
            Text(emoji, style: const TextStyle(fontSize: 20)),
            const SizedBox(height: 6),
            Text(value == null ? '—' : '$value$unit',
                style:
                    TextStyle(color: color, fontSize: 17, fontWeight: FontWeight.w800)),
            Text(label, style: const TextStyle(color: Colors.black54, fontSize: 11)),
          ]),
        ),
      );

  Widget step(IconData icon, VoidCallback? onTap) => IconButton(
        onPressed: onTap,
        icon: Icon(icon),
        color: orange,
        disabledColor: Colors.black26,
      );

  Widget pill(String text, Color color) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(text, style: TextStyle(color: color, fontWeight: FontWeight.w700)),
      );

  Widget orderBar(Map d) {
    final slot = d['todaySlot'] as String?;
    final left = (d['specialLeft'] ?? 0) as int;
    final when = slot != null ? 'Today $slot' : 'Tomorrow';
    final max = slot != null ? 10 : left;
    final key = '${widget.dishId}-$when';
    final cart = ref.watch(cartProvider);
    final inCart = cart[key]?.qty ?? 0;
    final canAdd = max - inCart;
    final price = d['price'] as int;

    CartItem item(int count) =>
        CartItem('${d['name']}', '${d['chefName']}', when, price, max, count);

    return Container(
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 10),
      decoration: premiumCard(),
      child: SafeArea(
        top: false,
        child: max <= 0
            ? const Padding(
                padding: EdgeInsets.all(12),
                child: Text('Not available to order right now. View only.',
                    textAlign: TextAlign.center),
              )
            : Column(mainAxisSize: MainAxisSize.min, children: [
                Row(children: [
                  Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF1E8),
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: Row(children: [
                      step(Icons.remove_rounded,
                          qty > 1 ? () => setState(() => qty--) : null),
                      Text('$qty',
                          style: const TextStyle(
                              fontSize: 18, fontWeight: FontWeight.w800)),
                      step(Icons.add_rounded,
                          qty < canAdd ? () => setState(() => qty++) : null),
                    ]),
                  ),
                  const Spacer(),
                  Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                    Text('₹${price * qty}',
                        style: const TextStyle(
                            fontSize: 24, fontWeight: FontWeight.w800, color: ink)),
                    Text(when,
                        style: const TextStyle(color: Colors.black45, fontSize: 12)),
                  ]),
                ]),
                const SizedBox(height: 12),
                Row(children: [
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: orange,
                        side: const BorderSide(color: orange, width: 1.6),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18)),
                        minimumSize: const Size.fromHeight(54),
                      ),
                      onPressed: canAdd > 0
                          ? () {
                              ref
                                  .read(cartProvider.notifier)
                                  .change(key, qty.clamp(1, canAdd), item(0));
                              setState(() => qty = 1);
                            }
                          : null,
                      child: const Text('Add to Cart'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: GradientButton(
                      label: 'Order Now',
                      colors: const [Color(0xFFFF8A3D), Color(0xFFFF5A2C)],
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => CheckoutScreen(
                              buyNow: MapEntry(key, item(qty.clamp(1, max)))),
                        ),
                      ),
                    ),
                  ),
                ]),
                if (cart.isNotEmpty)
                  TextButton(
                    onPressed: () => Navigator.push(context,
                        MaterialPageRoute(builder: (_) => const CartScreen())),
                    child: Text(
                        'View Cart (${cart.values.fold(0, (sum, i) => sum + i.qty)}) →'),
                  ),
              ]),
      ),
    );
  }

  Widget page(Map d) => CustomScrollView(slivers: [
        SliverAppBar(
          expandedHeight: 300,
          pinned: true,
          backgroundColor: purples.first,
          foregroundColor: Colors.white,
          flexibleSpace: FlexibleSpaceBar(
            background: Stack(fit: StackFit.expand, children: [
              Photo(name: '${d['name']}', height: 340),
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.center,
                    colors: [Color(0x992A0845), Colors.transparent],
                  ),
                ),
              ),
            ]),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.all(16),
          sliver: SliverList.list(children: [
            card(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Wrap(spacing: 8, runSpacing: 8, children: [
                d['isVeg'] == true
                    ? pill('● Vegetarian', const Color(0xFF12A866))
                    : pill('● Non-veg', Colors.red),
                if ((d['specialLeft'] ?? 0) > 0 && d['todaySlot'] == null)
                  pill('${d['specialLeft']} plates left', orange),
              ]),
              const SizedBox(height: 12),
              Text('${d['name']}',
                  style: const TextStyle(
                      fontSize: 27, fontWeight: FontWeight.w800, color: ink)),
              const SizedBox(height: 6),
              Text('👨‍🍳 Made by ${d['chefName']}',
                  style: const TextStyle(color: Colors.black54)),
              if (d['description'] != null) ...[
                const SizedBox(height: 10),
                Text('${d['description']}'),
              ],
            ])),
            card(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Nutrition Facts',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
              const SizedBox(height: 14),
              Row(children: [
                fact('🔥', 'Calories', d['calories'], '', orange),
                fact('💪', 'Protein', d['protein'], 'g', const Color(0xFF12A866)),
                fact('🌾', 'Carbs', d['carbs'], 'g', const Color(0xFF5B25A8)),
                fact('🥑', 'Fats', d['fats'], 'g', const Color(0xFFB5497A)),
              ]),
            ])),
            card(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('⚠️ Allergens',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
              const SizedBox(height: 8),
              Text('${d['allergens'] ?? 'Not provided for this dish.'}',
                  style: const TextStyle(color: Colors.black54)),
            ])),
          ]),
        ),
      ]);

  @override
  Widget build(BuildContext context) {
    final dish = ref.watch(dishProvider(widget.dishId));

    return Scaffold(
      backgroundColor: cream,
      bottomNavigationBar: dish.hasValue ? orderBar(dish.requireValue) : null,
      body: dish.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, __) => Center(
          child: TextButton(
            onPressed: () => ref.invalidate(dishProvider(widget.dishId)),
            child: const Text('Could not load. Tap to retry.'),
          ),
        ),
        data: page,
      ),
    );
  }
}