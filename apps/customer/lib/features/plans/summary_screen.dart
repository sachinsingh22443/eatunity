import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_shared/flutter_shared.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import '../address/address_screen.dart';
import '../home/widgets/home_header.dart';
import '../my_plan/my_plan_provider.dart';
import 'chef_select_screen.dart';
import 'plan_ui.dart';

const _green = Color(0xFF12A866);
const _purple = [Color(0xFF3B0A63), Color(0xFF8B35B0)];

class SummaryScreen extends ConsumerStatefulWidget {
  const SummaryScreen({super.key, required this.selection});
  final Map<String, dynamic> selection;

  @override
  ConsumerState<SummaryScreen> createState() => _SummaryScreenState();
}

class _SummaryScreenState extends ConsumerState<SummaryScreen> {
  final razorpay = Razorpay();
  late Future<Response<dynamic>> quote = load();
  bool useWallet = false;
  bool busy = false;

  Map<String, dynamic> get body => {
        'code': widget.selection['plan']['code'],
        'days': widget.selection['days'],
        'meals': widget.selection['meals'],
        'skipDays': widget.selection['skipDays'],
      };

  Future<Response<dynamic>> load() => api.post('/plans/quote', data: body);

  @override
  void initState() {
    super.initState();
    razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, onSuccess);
    razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, onFailure);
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
    ref.invalidate(myPlanProvider);
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Plan activated 🎉')));
    Navigator.popUntil(context, (route) => route.isFirst);
  }

  Future<void> pay(String addressId) async {
    setState(() => busy = true);
    try {
      final res = await api.post('/payments/create', data: {
        ...body,
        'chefId': widget.selection['chefId'],
        'addressId': addressId,
        'useWallet': useWallet,
      });
      if (res.data['paid'] == true) return done();
      razorpay.open({
        'key': res.data['keyId'],
        'order_id': res.data['orderId'],
        'amount': res.data['amount'],
        'name': 'EatUnity',
        'description': '${widget.selection['plan']['name']}',
        'theme': {'color': '#FF6B2C'},
      });
    } on DioException catch (e) {
      stop(errorText(e));
    }
  }

  Future<void> onSuccess(PaymentSuccessResponse response) async {
    try {
      await api.post('/payments/verify', data: {
        'orderId': response.orderId,
        'paymentId': response.paymentId,
        'signature': response.signature,
      });
      done();
    } on DioException catch (e) {
      stop(errorText(e));
    }
  }

  void onFailure(PaymentFailureResponse response) => stop('Payment not completed.');

  Future<void> addAddress() async {
    await Navigator.push(
        context, MaterialPageRoute(builder: (_) => const AddAddressScreen()));
    if (mounted) ref.invalidate(addressesProvider);
  }

  BoxDecoration card([Color border = Colors.transparent]) => BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: border, width: 1.6),
        boxShadow: const [
          BoxShadow(color: Color(0x143B0A63), blurRadius: 24, offset: Offset(0, 10)),
        ],
      );

  Widget title(IconData icon, String text) => Padding(
        padding: const EdgeInsets.fromLTRB(4, 8, 4, 12),
        child: Row(children: [
          Icon(icon, color: orangeColors.first, size: 22),
          const SizedBox(width: 8),
          Text(text,
              style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800, color: ink)),
        ]),
      );

  Widget addressCard(Map a, bool on) => GestureDetector(
        onTap: () => ref.read(selectedAddressProvider.notifier).select('${a['id']}'),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: card(on ? orangeColors.first : Colors.transparent),
          child: Row(children: [
            CircleAvatar(
              backgroundColor: on ? orangeColors.first : const Color(0xFFF4F1F6),
              child: Icon(
                a['label'] == 'Office' ? Icons.work_rounded : Icons.home_rounded,
                color: on ? Colors.white : Colors.black45,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('${a['label']}', style: const TextStyle(fontWeight: FontWeight.w800)),
                Text('${a['flat']}, ${a['area']}',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Colors.black54)),
              ]),
            ),
            if (on) Icon(Icons.check_circle_rounded, color: orangeColors.first),
          ]),
        ),
      );

  Widget line(String label, String value, [Color color = ink]) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text(label, style: const TextStyle(color: Colors.black54)),
          Text(value, style: TextStyle(color: color, fontWeight: FontWeight.w700)),
        ]),
      );

  Widget orderCard() {
    final s = widget.selection;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: _purple),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('✨ YOUR PLAN',
            style: TextStyle(color: Color(0xFFFFC38F), fontWeight: FontWeight.w800)),
        const SizedBox(height: 8),
        Text('${s['plan']['name']}',
            style: const TextStyle(
                color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800)),
        const SizedBox(height: 6),
        Text(
            '${s['days']} days · ${(s['meals'] as List).join(' + ')}\nChef ${s['chefName']}',
            style: const TextStyle(color: Colors.white70, height: 1.5)),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    final wallet = ((ref.watch(myPlanProvider).value?['walletPaise'] ?? 0) as num) / 100;
    final addresses = ref.watch(addressesProvider);
    final items = (addresses.value ?? []).cast<Map>();
    final saved = ref.watch(selectedAddressProvider);
    final address = items.where((a) => a['id'] == saved).firstOrNull ?? items.firstOrNull;

    return FutureBuilder(
      future: quote,
      builder: (context, snapshot) {
        final ready = snapshot.connectionState == ConnectionState.done && snapshot.hasData;
        final data = ready ? snapshot.data!.data as Map : null;
        final total = ((data?['total'] ?? 0) as num).toDouble();
        final used = useWallet ? wallet.clamp(0, total).toDouble() : 0.0;
        final online = total - used;

        return AnnotatedRegion(
          value: SystemUiOverlayStyle.light,
          child: Scaffold(
            backgroundColor: cream,
            body: ListView(padding: EdgeInsets.zero, children: [
              const PurpleHeader(title: 'Checkout', subtitle: 'One step to your healthy meals'),
              Padding(
                padding: const EdgeInsets.all(18),
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  orderCard(),
                  const SizedBox(height: 14),
                  title(Icons.location_on_rounded, 'Deliver to'),
                  if (addresses.isLoading) const LinearProgressIndicator(),
                  if (addresses.hasError)
                    TextButton(
                      onPressed: () => ref.invalidate(addressesProvider),
                      child: const Text('Could not load. Tap to retry.'),
                    ),
                  for (final a in items) addressCard(a, a['id'] == address?['id']),
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
                    icon: const Icon(Icons.add_rounded),
                    label: const Text('Add new address'),
                    onPressed: addAddress,
                  ),
                  const SizedBox(height: 14),
                  title(Icons.receipt_long_rounded, 'Bill details'),
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: card(),
                    child: data != null
                        ? Column(children: [
                            line('Food (${data['mealCount']} meals)', '₹${data['gross']}'),
                            line('Plan discount', '-₹${data['discount']}', _green),
                            if (used > 0)
                              line('Wallet', '-₹${used.toStringAsFixed(2)}', _green),
                            const Divider(height: 22),
                            line('To pay', '₹${online.toStringAsFixed(2)}'),
                            if (widget.selection['plan']['code'] != 'normal')
                              const Text('Gym and trainer fees: to be decided.',
                                  style: TextStyle(fontSize: 12, color: Colors.black45)),
                          ])
                        : snapshot.hasError
                            ? Column(children: [
                                Text(errorText(snapshot.error!)),
                                TextButton(
                                  onPressed: () => setState(() {
                                    quote = load();
                                  }),
                                  child: const Text('Retry'),
                                ),
                              ])
                            : const Center(child: CircularProgressIndicator()),
                  ),
                  const SizedBox(height: 14),
                  title(Icons.payments_rounded, 'Payment method'),
                  Container(
                    decoration: card(),
                    child: Material(
                      type: MaterialType.transparency,
                      child: Column(children: [
                        SwitchListTile(
                          secondary: const Icon(Icons.account_balance_wallet_rounded),
                          title: const Text('Use wallet'),
                          subtitle: Text('Balance ₹${wallet.toStringAsFixed(2)}'),
                          value: useWallet,
                          onChanged: wallet > 0 && !busy
                              ? (v) => setState(() => useWallet = v)
                              : null,
                        ),
                        const Divider(height: 1),
                        const ListTile(
                          leading: Icon(Icons.credit_card_rounded),
                          title: Text('UPI, Card, Netbanking'),
                          subtitle: Text('Secured by Razorpay'),
                          trailing: Icon(Icons.verified_user_rounded, color: _green),
                        ),
                      ]),
                    ),
                  ),
                ]),
              ),
            ]),
            bottomNavigationBar: Container(
              padding: const EdgeInsets.fromLTRB(18, 14, 18, 12),
              decoration: card(),
              child: SafeArea(
                top: false,
                child: AbsorbPointer(
                  absorbing: busy || !ready,
                  child: Opacity(
                    opacity: ready ? 1 : 0.5,
                    child: GradientButton(
                      label: busy || !ready
                          ? 'Please wait...'
                          : address == null
                              ? 'Add delivery address'
                              : online < 0.01
                                  ? 'Pay with Wallet'
                                  : '🔒 Pay ₹${online.toStringAsFixed(2)}',
                      colors: orangeColors,
                      onTap: address == null ? addAddress : () => pay('${address['id']}'),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}