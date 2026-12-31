import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'day_view_screen.dart';
import 'history_screen.dart';
import 'my_plan_provider.dart';

String rupees(num paise) => '₹${(paise / 100).toStringAsFixed(2)}';

class WalletScreen extends ConsumerStatefulWidget {
  const WalletScreen({super.key});

  @override
  ConsumerState<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends ConsumerState<WalletScreen> {
  String type = 'All';
  String period = 'All time';
  DateTimeRange? range;

  String day(DateTime d) => d.toIso8601String().substring(0, 10);

  Future<void> refresh() async {
    ref.invalidate(myPlanProvider);
    ref.invalidate(historyProvider);
  }

  Future<void> pickPeriod(String value) async {
    final now = DateTime.now();
    DateTimeRange? next;

    if (value == '7 days' || value == '30 days') {
      final days = value == '7 days' ? 6 : 29;
      next = DateTimeRange(start: now.subtract(Duration(days: days)), end: now);
    } else if (value == 'Custom') {
      next = await showDateRangePicker(
          context: context, firstDate: DateTime(2026), lastDate: DateTime(2028));
      if (next == null) return;
    }
    if (!mounted) return;
    setState(() {
      period = value;
      range = next;
    });
  }

  Widget chips(List<String> options, String selected, void Function(String) pick) => Wrap(
        spacing: 8,
        children: [
          for (final option in options)
            ChoiceChip(
              label: Text(option),
              selected: selected == option,
              selectedColor: const Color(0xFFFFE3D3),
              shape: const StadiumBorder(),
              onSelected: (_) => pick(option),
            ),
        ],
      );

  Widget total(String label, num paise, Color color) => Expanded(
        child: Container(
          margin: const EdgeInsets.all(4),
          padding: const EdgeInsets.all(14),
          decoration: premiumCard(),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(label, style: const TextStyle(color: Colors.black54)),
            Text(rupees(paise),
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: color)),
          ]),
        ),
      );

  Widget tile(Map item) {
    final added = item['status'] == 'Added';
    final color = added ? const Color(0xFF12A866) : Colors.red;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: premiumCard(),
      child: Material(
        type: MaterialType.transparency,
        child: ListTile(
          leading: CircleAvatar(
            backgroundColor: color.withValues(alpha: 0.12),
            child: Icon(added ? Icons.arrow_downward_rounded : Icons.arrow_upward_rounded,
                color: color),
          ),
          title: Text('${item['title']}', style: const TextStyle(fontWeight: FontWeight.w700)),
          subtitle: Text('${item['date']}'),
          trailing: Text('${added ? '+' : '-'}${rupees(item['amountPaise'] as num)}',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: color)),
        ),
      ),
    );
  }

  List<Widget> transactions(Map data) {
    final inPeriod = (data['wallet'] as List).cast<Map>().where((item) {
      if (range == null) return true;
      final date = item['date'] as String;
      return date.compareTo(day(range!.start)) >= 0 && date.compareTo(day(range!.end)) <= 0;
    }).toList();

    num sum(String status) => inPeriod
        .where((i) => i['status'] == status)
        .fold<num>(0, (value, i) => value + (i['amountPaise'] as num));

    final items = inPeriod.where((i) => type == 'All' || i['status'] == type).toList();

    return [
      Row(children: [
        total('Added', sum('Added'), const Color(0xFF12A866)),
        total('Used', sum('Used'), Colors.red),
      ]),
      const SizedBox(height: 14),
      if (items.isEmpty)
        const Padding(
          padding: EdgeInsets.all(32),
          child: Center(child: Text('No transactions found.')),
        ),
      for (final item in items) tile(item),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final balance = ref.watch(myPlanProvider).value?['walletPaise'] as num?;

    return Scaffold(
      backgroundColor: const Color(0xFFFFF8F5),
      appBar: AppBar(backgroundColor: const Color(0xFFFFF8F5), title: const Text('My Wallet')),
      body: RefreshIndicator(
        onRefresh: refresh,
        child: ListView(padding: const EdgeInsets.all(18), children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: premiumCard(purples),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Icon(Icons.account_balance_wallet_rounded, color: Colors.white),
              const SizedBox(height: 12),
              const Text('Available balance', style: TextStyle(color: Colors.white70)),
              Text(balance == null ? '...' : rupees(balance),
                  style: const TextStyle(
                      color: Colors.white, fontSize: 38, fontWeight: FontWeight.w800)),
            ]),
          ),
          const SizedBox(height: 22),
          const Text('Transactions',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          chips(['All', 'Added', 'Used'], type, (v) => setState(() => type = v)),
          chips(['All time', '7 days', '30 days', 'Custom'], period, pickPeriod),
          if (range != null)
            Text('${day(range!.start)} to ${day(range!.end)}',
                style: const TextStyle(color: Colors.black45)),
          const SizedBox(height: 12),
          ...ref.watch(historyProvider).when(
                loading: () => [const Center(child: CircularProgressIndicator())],
                error: (_, __) => [
                  TextButton(
                      onPressed: refresh, child: const Text('Could not load. Tap to retry.')),
                ],
                data: transactions,
              ),
        ]),
      ),
    );
  }
}