import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_shared/flutter_shared.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import '../address/address_screen.dart';
import '../home/widgets/home_header.dart';
import '../my_plan/day_view_screen.dart';
import '../my_plan/my_plan_provider.dart';
import '../plans/plan_ui.dart';
import 'cart.dart';

class CheckoutScreen extends ConsumerStatefulWidget {
  const CheckoutScreen({super.key, this.buyNow});
  final MapEntry<String, CartItem>? buyNow; // Order Now wala item

  @override
  ConsumerState<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends ConsumerState<CheckoutScreen> {
  final razorpay = Razorpay();
  String method = 'ONLINE';
  bool useWallet = false, busy = false;
  String? orderId, quotedFor;
  Future<Response<dynamic>>? quote;

  List<MapEntry<String, CartItem>> get entries =>
      widget.buyNow != null ? [widget.buyNow!] : ref.read(cartProvider).entries.toList();

  List<Map> get items => [
        for (final e in entries)
          {'dishId': e.key.substring(0, 36), 'when': e.value.when, 'qty': e.value.qty},
      ];

  @override
  void initState() {
    super.initState();
    razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, onSuccess);
    razorpay.on(Razorpay.EVENT_PAYMENT_ERROR,
        (PaymentFailureResponse _) => stop('Payment not completed.'));
  }

  @override
  void dispose() {
    razorpay.clear();
    super.dispose();
  }

  void stop(String text) {
    if (!mounted) return;
    setState(() => busy = false);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  void done() {
    if (!mounted) return;
    if (widget.buyNow == null) ref.read(cartProvider.notifier).clear();
    ref.invalidate(myPlanProvider);
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Order placed 🎉')));
    Navigator.popUntil(context, (route) => route.isFirst);
  }

  Future<void> place(String addressId) async {
    setState(() => busy = true);
    try {
      final res = await api.post('/orders', data: {
        'items': items,
        'addressId': addressId,
        'method': method,
        'useWallet': useWallet,
      });
      if (res.data['placed'] == true) return done();
      orderId = '${res.data['orderId']}';
      razorpay.open({
        'key': res.data['keyId'],
        'order_id': res.data['razorpayId'],
        'amount': res.data['amount'],
        'name': 'EatUnity',
        'theme': {'color': '#FF6B2C'},
      });
    } on DioException catch (e) {
      stop(errorText(e));
    }
  }

  Future<void> onSuccess(PaymentSuccessResponse response) async {
    try {
      await api.post('/orders/$orderId/verify',
          data: {'paymentId': response.paymentId, 'signature': response.signature});
      done();
    } on DioException catch (e) {
      stop(errorText(e));
    }
  }

  Widget box(Widget child) => Container(
        margin: const EdgeInsets.fromLTRB(18, 0, 18, 14),
        padding: const EdgeInsets.all(14),
        decoration: premiumCard(),
        child: Material(type: MaterialType.transparency, child: child),
      );

  Widget choice(String title, IconData icon, bool on, VoidCallback onTap) => ListTile(
        leading: Icon(icon),
        title: Text(title),
        trailing: Icon(on ? Icons.radio_button_checked : Icons.radio_button_off, color: orange),
        onTap: onTap,
      );

  Widget row(String label, String value) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Row(children: [
          Expanded(child: Text(label, style: const TextStyle(color: Colors.black54))),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w700)),
        ]),
      );

  @override
  Widget build(BuildContext context) {
    final addresses = (ref.watch(addressesProvider).value ?? []).cast<Map>();
    final saved = ref.watch(selectedAddressProvider);
    final address = addresses.where((a) => a['id'] == saved).firstOrNull ?? addresses.firstOrNull;
    final wallet = ((ref.watch(myPlanProvider).value?['walletPaise'] ?? 0) as num) / 100;

    if (address != null && quotedFor != address['id']) {
      quotedFor = '${address['id']}';
      quote = api.post('/orders/quote', data: {'items': items, 'addressId': quotedFor});
    }

    return Scaffold(
      backgroundColor: cream,
      body: ListView(padding: EdgeInsets.zero, children: [
        const PurpleHeader(title: 'Checkout', subtitle: 'Fresh home food on the way'),
        const SizedBox(height: 16),
        box(Column(children: [
          for (final e in entries)
            row('${e.value.name} × ${e.value.qty} (${e.value.when})',
                '₹${e.value.price * e.value.qty}'),
        ])),
        box(Column(children: [
          for (final a in addresses)
            choice('${a['label']}: ${a['flat']}, ${a['area']}', Icons.location_on_rounded,
                a['id'] == address?['id'],
                () => ref.read(selectedAddressProvider.notifier).select('${a['id']}')),
          TextButton(
            onPressed: () async {
              await Navigator.push(
                  context, MaterialPageRoute(builder: (_) => const AddAddressScreen()));
              if (mounted) ref.invalidate(addressesProvider);
            },
            child: const Text('+ Add new address'),
          ),
        ])),
        box(Column(children: [
          choice('UPI, Card, Netbanking', Icons.credit_card_rounded, method == 'ONLINE',
              () => setState(() => method = 'ONLINE')),
          choice('Cash on Delivery', Icons.payments_rounded, method == 'COD',
              () => setState(() => method = 'COD')),
          SwitchListTile(
            title: Text('Use wallet (₹${wallet.toStringAsFixed(2)})'),
            value: useWallet,
            onChanged: wallet > 0 ? (v) => setState(() => useWallet = v) : null,
          ),
        ])),
        if (address != null)
          FutureBuilder(
            future: quote,
            builder: (_, snapshot) {
              if (snapshot.connectionState != ConnectionState.done) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError) {
                return box(Text(errorText(snapshot.error!)));
              }
              final bill = snapshot.data!.data as Map;
              final total = (bill['total'] as num).toDouble();
              final pay = total - (useWallet ? wallet.clamp(0, total).toDouble() : 0);

              return Column(children: [
                box(Column(children: [
                  row('Items', '₹${bill['subtotal']}'),
                  row('Delivery fee', '₹${bill['deliveryFee']}'),
                  row('Tax', '₹${bill['tax']}'),
                  const Divider(),
                  row('To pay', '₹${pay.toStringAsFixed(2)}'),
                ])),
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 0, 18, 30),
                  child: AbsorbPointer(
                    absorbing: busy,
                    child: GradientButton(
                      label: busy ? 'Please wait...' : 'Place Order',
                      colors: const [Color(0xFFFF7A2F), Color(0xFFFF5A2C)],
                      onTap: () => place('${address['id']}'),
                    ),
                  ),
                ),
              ]);
            },
          ),
      ]),
    );
  }
}