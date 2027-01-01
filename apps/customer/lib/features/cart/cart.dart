import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../chef/chefs_screen.dart';
import '../my_plan/day_view_screen.dart';
import '../plans/plan_ui.dart';
import 'checkout_screen.dart';

class CartItem {
  const CartItem(this.name, this.chef, this.when, this.price, this.max, [this.qty = 1]);
  final String name, chef, when;
  final int price, max, qty;
  CartItem copy(int qty) => CartItem(name, chef, when, price, max, qty);
}

final cartProvider = NotifierProvider<Cart, Map<String, CartItem>>(Cart.new);

class Cart extends Notifier<Map<String, CartItem>> {
  @override
  Map<String, CartItem> build() => {};

  void clear() => state = {};

  void change(String key, int by, [CartItem? item]) {
    final current = state[key] ?? item?.copy(0);
    if (current == null) return;
    final qty = (current.qty + by).clamp(0, current.max);
    final next = {...state};
    if (qty == 0) {
      next.remove(key);
    } else {
      next[key] = current.copy(qty);
    }
    state = next;
  }
}

class CartBar extends ConsumerWidget {
  const CartBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = ref.watch(cartProvider).values;
    if (items.isEmpty) return const SizedBox.shrink();
    final count = items.fold(0, (sum, i) => sum + i.qty);
    final total = items.fold(0, (sum, i) => sum + i.qty * i.price);
    const white = TextStyle(color: Colors.white, fontWeight: FontWeight.w800);

    return SafeArea(
      top: false,
      child: GestureDetector(
        onTap: () => Navigator.push(
            context, MaterialPageRoute(builder: (_) => const CartScreen())),
        child: Container(
          margin: const EdgeInsets.fromLTRB(14, 6, 14, 10),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          decoration: premiumCard(purples),
          child: Row(children: [
            const Icon(Icons.shopping_bag_rounded, color: Colors.white),
            const SizedBox(width: 12),
            Expanded(child: Text('$count items · ₹$total', style: white)),
            const Text('View Cart →', style: white),
          ]),
        ),
      ),
    );
  }
}

class CartScreen extends ConsumerWidget {
  const CartScreen({super.key});

  Widget line(String key, CartItem item, Cart cart) => Container(
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 14),
        padding: const EdgeInsets.all(12),
        decoration: premiumCard(),
        child: Row(children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: Photo(name: item.name, height: 76, width: 76),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(item.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w800)),
              Text('${item.chef} · ${item.when}',
                  style: const TextStyle(color: Colors.black54, fontSize: 12)),
              const SizedBox(height: 6),
              Text('₹${item.price * item.qty}',
                  style: const TextStyle(
                      color: orange, fontSize: 17, fontWeight: FontWeight.w800)),
            ]),
          ),
          Container(
            decoration: BoxDecoration(
              color: const Color(0xFFFFF1E8),
              borderRadius: BorderRadius.circular(30),
            ),
            child: Row(children: [
              IconButton(
                visualDensity: VisualDensity.compact,
                color: orange,
                onPressed: () => cart.change(key, -1),
                icon: Icon(item.qty == 1
                    ? Icons.delete_outline_rounded
                    : Icons.remove_rounded),
              ),
              Text('${item.qty}', style: const TextStyle(fontWeight: FontWeight.w800)),
              IconButton(
                visualDensity: VisualDensity.compact,
                color: orange,
                onPressed: item.qty < item.max ? () => cart.change(key, 1) : null,
                icon: const Icon(Icons.add_rounded),
              ),
            ]),
          ),
        ]),
      );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = ref.watch(cartProvider);
    final total = items.values.fold(0, (sum, i) => sum + i.qty * i.price);
    final cart = ref.read(cartProvider.notifier);

    return Scaffold(
      backgroundColor: cream,
      body: ListView(padding: EdgeInsets.zero, children: [
        const PurpleHeader(title: 'Your Cart', subtitle: 'Fresh, home-cooked and yours'),
        const SizedBox(height: 18),
        if (items.isEmpty)
          const Padding(
            padding: EdgeInsets.all(48),
            child: Column(children: [
              Icon(Icons.shopping_bag_outlined, size: 72, color: Colors.black26),
              SizedBox(height: 12),
              Text('Your cart is empty.'),
            ]),
          ),
        for (final entry in items.entries) line(entry.key, entry.value, cart),
        if (items.isNotEmpty)
          Container(
            margin: const EdgeInsets.fromLTRB(16, 4, 16, 24),
            padding: const EdgeInsets.all(18),
            decoration: premiumCard(),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                const Expanded(child: Text('Item total')),
                Text('₹$total',
                    style:
                        const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
              ]),
              const SizedBox(height: 6),
              const Text('Delivery fee and taxes are added at checkout.',
                  style: TextStyle(color: Colors.black45, fontSize: 12)),
            ]),
          ),
      ]),
      bottomNavigationBar: items.isEmpty
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: GradientButton(
                  label: 'Proceed to Checkout · ₹$total',
                  colors: const [Color(0xFFFF8A3D), Color(0xFFFF5A2C)],
                  onTap: () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => const CheckoutScreen())),
                ),
              ),
            ),
    );
  }
}