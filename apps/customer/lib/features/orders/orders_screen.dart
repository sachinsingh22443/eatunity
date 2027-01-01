import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_shared/flutter_shared.dart';
import '../address/address_screen.dart';
import '../my_plan/day_view_screen.dart';
import '../my_plan/my_plan_provider.dart';

final ordersProvider =
    FutureProvider.autoDispose<List>((ref) async => (await api.get('/orders')).data as List);

const _steps = ['PLACED', 'ACCEPTED', 'PREPARING', 'OUT_FOR_DELIVERY', 'DELIVERED'];
const _labels = ['Placed', 'Accepted', 'Preparing', 'On the way', 'Delivered'];

class OrdersScreen extends ConsumerStatefulWidget {
  const OrdersScreen({super.key});

  @override
  ConsumerState<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends ConsumerState<OrdersScreen> {
  String filter = 'Active';

  bool matches(Map order) {
    final status = order['status'];
    if (filter == 'Cancelled') return status == 'CANCELLED';
    if (filter == 'Delivered') return status == 'DELIVERED';
    return status != 'CANCELLED' && status != 'DELIVERED';
  }

  Future<void> cancel(String id) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: const Text('Cancel this order?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialog, false), child: const Text('No')),
          TextButton(onPressed: () => Navigator.pop(dialog, true), child: const Text('Yes')),
        ],
      ),
    );
    if (yes != true || !mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    try {
      await api.post('/orders/$id/cancel');
      messenger.showSnackBar(const SnackBar(content: Text('Order cancelled.')));
    } on DioException catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(errorText(e))));
    }
    if (!mounted) return;
    ref.invalidate(ordersProvider);
    ref.invalidate(myPlanProvider);
  }

  Widget card(Map order) {
    final step = _steps.indexOf('${order['status']}');
    final cancelled = order['status'] == 'CANCELLED';

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(18),
      decoration: premiumCard(),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(
            child: Text('#${'${order['id']}'.substring(0, 8).toUpperCase()}',
                style: const TextStyle(fontWeight: FontWeight.w800)),
          ),
          Text(cancelled ? 'Cancelled' : _labels[step < 0 ? 0 : step],
              style: TextStyle(
                  fontWeight: FontWeight.w800, color: cancelled ? Colors.red : orange)),
        ]),
        const SizedBox(height: 8),
        for (final item in order['items'] as List)
          Text('${item['name']} × ${item['qty']} · ${'${item['date']}'.substring(0, 10)} '
              '${item['slot'] == 'Tomorrow' ? '' : item['slot']}'),
        const SizedBox(height: 8),
        Text('₹${order['total']} · ${order['method'] == 'COD' ? 'Cash on Delivery' : 'Online'}',
            style: const TextStyle(fontWeight: FontWeight.w800)),
        if (!cancelled) ...[
          const SizedBox(height: 14),
          Row(children: [
            for (var i = 0; i < _steps.length; i++)
              Expanded(
                child: Column(children: [
                  Icon(i <= step ? Icons.check_circle : Icons.circle_outlined,
                      size: 20,
                      color: i <= step ? const Color(0xFF12A866) : Colors.black26),
                  FittedBox(child: Text(_labels[i], style: const TextStyle(fontSize: 10))),
                ]),
              ),
          ]),
        ],
        if (order['canCancel'] == true)
          TextButton(
            onPressed: () => cancel('${order['id']}'),
            child: const Text('Cancel order', style: TextStyle(color: Colors.red)),
          ),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) => RefreshIndicator(
        onRefresh: () => ref.refresh(ordersProvider.future),
        child: ListView(padding: const EdgeInsets.all(16), children: [
          const Text('My Orders', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800)),
          const SizedBox(height: 10),
          Wrap(spacing: 8, children: [
            for (final option in ['Active', 'Delivered', 'Cancelled'])
              ChoiceChip(
                label: Text(option),
                selected: filter == option,
                onSelected: (_) => setState(() => filter = option),
              ),
          ]),
          const SizedBox(height: 14),
          ...ref.watch(ordersProvider).when(
                loading: () => [const Center(child: CircularProgressIndicator())],
                error: (_, __) => [
                  TextButton(
                    onPressed: () => ref.invalidate(ordersProvider),
                    child: const Text('Could not load. Tap to retry.'),
                  ),
                ],
                data: (orders) {
                  final list = orders.cast<Map>().where(matches).toList();
                  if (list.isEmpty) return [const Text('No orders here yet.')];
                  return [for (final order in list) card(order)];
                },
              ),
        ]),
      );
}