import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../my_plan/day_view_screen.dart';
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

  // Order place hone ke baad cart khaali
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

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: FilledButton(
          style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF3B0A63),
              minimumSize: const Size.fromHeight(56)),
          onPressed: () => Navigator.push(
              context, MaterialPageRoute(builder: (_) => const CartScreen())),
          child: Text('$count items · ₹$total      View Cart →'),
        ),
      ),
    );
  }
}

class CartScreen extends ConsumerWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = ref.watch(cartProvider);
    final total = items.values.fold(0, (sum, i) => sum + i.qty * i.price);
    final cart = ref.read(cartProvider.notifier);

    return Scaffold(
      backgroundColor: const Color(0xFFFFF8F5),
      appBar: AppBar(
          backgroundColor: const Color(0xFFFFF8F5), title: const Text('Your Cart')),
      bottomNavigationBar: items.isEmpty
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: FilledButton(
                  style: FilledButton.styleFrom(
                      backgroundColor: orange, minimumSize: const Size.fromHeight(54)),
                  onPressed: () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => const CheckoutScreen())),
                  child: Text('Proceed to Checkout · ₹$total'),
                ),
              ),
            ),
      body: items.isEmpty
          ? const Center(child: Text('Your cart is empty.'))
          : ListView(padding: const EdgeInsets.all(16), children: [
              for (final entry in items.entries)
                Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(14),
                  decoration: premiumCard(),
                  child: Row(children: [
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(entry.value.name,
                            style: const TextStyle(fontWeight: FontWeight.w800)),
                        Text('${entry.value.chef} · ${entry.value.when}',
                            style: const TextStyle(color: Colors.black54, fontSize: 12)),
                        Text('₹${entry.value.price * entry.value.qty}',
                            style: const TextStyle(color: orange, fontWeight: FontWeight.w800)),
                      ]),
                    ),
                    IconButton(
                        onPressed: () => cart.change(entry.key, -1),
                        icon: const Icon(Icons.remove_circle_outline)),
                    Text('${entry.value.qty}'),
                    IconButton(
                        onPressed: () => cart.change(entry.key, 1),
                        icon: const Icon(Icons.add_circle_outline)),
                  ]),
                ),
              Text('Item total: ₹$total',
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
              const Text('Delivery fee and taxes are added at checkout.',
                  style: TextStyle(color: Colors.black45, fontSize: 12)),
            ]),
    );
  }
}

