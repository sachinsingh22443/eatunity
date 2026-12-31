import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_shared/flutter_shared.dart';
import 'day_view_screen.dart';

final historyProvider = FutureProvider.autoDispose<Map>(
    (ref) async => (await api.get('/subscriptions/history')).data as Map);

const _types = {
  'meals': ('Meals', Icons.restaurant_rounded),
  'plans': ('Plans', Icons.workspace_premium_rounded),
  'wallet': ('Wallet', Icons.account_balance_wallet_rounded),
};

const _statuses = {
  'meals': ['All', 'Upcoming', 'Past', 'Off'],
  'plans': ['All', 'Active', 'Ended'],
  'wallet': ['All', 'Added', 'Used'],
};

const _colors = {
  'Upcoming': Color(0xFF5B25A8),
  'Active': Color(0xFF12A866),
  'Added': Color(0xFF12A866),
  'Off': Colors.red,
  'Used': Colors.red,
  'Past': Colors.blueGrey,
  'Ended': Colors.blueGrey,
};

class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key});

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  String type = 'meals';
  String status = 'All';
  DateTimeRange? range;

  String day(DateTime d) => d.toIso8601String().substring(0, 10);

  Future<void> pickDates() async {
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2026),
      lastDate: DateTime(2028),
      initialDateRange: range,
    );
    if (picked != null && mounted) setState(() => range = picked);
  }

  Widget typeButton(String key) {
    final (label, icon) = _types[key]!;
    final on = type == key;
    final color = on ? Colors.white : Colors.black54;

    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() {
          type = key;
          status = 'All';
        }),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          margin: const EdgeInsets.all(4),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: premiumCard(on ? purples : null),
          child: Column(children: [
            Icon(icon, color: color),
            const SizedBox(height: 4),
            Text(label, style: TextStyle(color: color, fontWeight: FontWeight.w700)),
          ]),
        ),
      ),
    );
  }

  Widget statusChip(String value) {
    final on = status == value;

    return GestureDetector(
      onTap: () => setState(() => status = value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 9),
        decoration: BoxDecoration(
          color: on ? orange : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: on ? orange : const Color(0xFFE8E0EF)),
        ),
        child: Text(value,
            style: TextStyle(
                color: on ? Colors.white : Colors.black87, fontWeight: FontWeight.w700)),
      ),
    );
  }

  Widget card(Map item) {
    final color = _colors[item['status']] ?? Colors.blueGrey;
    final amount = ((item['amountPaise'] as num) / 100).toStringAsFixed(2);

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: premiumCard(),
      child: Row(children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Icon(_types[type]!.$2, color: color),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('${item['title']}', style: const TextStyle(fontWeight: FontWeight.w800)),
            const SizedBox(height: 4),
            Text('${item['date']}', style: const TextStyle(color: Colors.black45)),
          ]),
        ),
        Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Text('₹$amount',
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text('${item['status']}',
                style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w800)),
          ),
        ]),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: const Color(0xFFFFF8F5),
        appBar: AppBar(backgroundColor: const Color(0xFFFFF8F5), title: const Text('History')),
        body: ref.watch(historyProvider).when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (_, __) => Center(
                child: TextButton(
                  onPressed: () => ref.invalidate(historyProvider),
                  child: const Text('Could not load. Tap to retry.'),
                ),
              ),
              data: (data) {
                final items = (data[type] as List).cast<Map>().where((item) {
                  final date = item['date'] as String;
                  if (status != 'All' && item['status'] != status) return false;
                  if (range == null) return true;
                  return date.compareTo(day(range!.start)) >= 0 &&
                      date.compareTo(day(range!.end)) <= 0;
                }).toList();

                return RefreshIndicator(
                  onRefresh: () => ref.refresh(historyProvider.future),
                  child: ListView(padding: const EdgeInsets.all(16), children: [
                    Row(children: [for (final key in _types.keys) typeButton(key)]),
                    const SizedBox(height: 14),
                    Wrap(spacing: 8, runSpacing: 8, children: [
                      for (final value in _statuses[type]!) statusChip(value),
                    ]),
                    const SizedBox(height: 12),
                    Container(
                      decoration: premiumCard(),
                      child: Material(
                        type: MaterialType.transparency,
                        child: ListTile(
                          leading: const Icon(Icons.date_range_rounded, color: orange),
                          title: Text(range == null
                              ? 'All dates'
                              : '${day(range!.start)} to ${day(range!.end)}'),
                          trailing: range == null
                              ? const Icon(Icons.chevron_right_rounded)
                              : IconButton(
                                  icon: const Icon(Icons.close_rounded),
                                  onPressed: () => setState(() => range = null),
                                ),
                          onTap: pickDates,
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(4, 18, 4, 12),
                      child: Text('${items.length} records',
                          style: const TextStyle(
                              fontSize: 18, fontWeight: FontWeight.w800)),
                    ),
                    if (items.isEmpty)
                      const Padding(
                        padding: EdgeInsets.all(40),
                        child: Column(children: [
                          Icon(Icons.history_rounded, size: 56, color: Colors.black26),
                          Text('Nothing to show.'),
                        ]),
                      ),
                    for (final item in items) card(item),
                  ]),
                );
              },
            ),
      );
}