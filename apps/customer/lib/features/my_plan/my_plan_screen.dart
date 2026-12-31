import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../plans/choose_plan_screen.dart';
import 'day_view_screen.dart';
import 'history_screen.dart';
import 'my_plan_provider.dart';

const _planNames = {
  'normal': 'Normal Diet Plan',
  'gym': 'Gym + Diet Plan',
  'premium': 'Gym + Dietitian + Trainer',
};

class MyPlanScreen extends ConsumerStatefulWidget {
  const MyPlanScreen({super.key});

  @override
  ConsumerState<MyPlanScreen> createState() => _MyPlanScreenState();
}

class _MyPlanScreenState extends ConsumerState<MyPlanScreen> {
  bool showAll = false;

  void open(Widget screen) =>
      Navigator.push(context, MaterialPageRoute(builder: (_) => screen));

  Widget heading(String text) => Padding(
        padding: const EdgeInsets.fromLTRB(4, 24, 4, 12),
        child: Text(text, style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w800)),
      );

  Widget stat(String value, String label) => Expanded(
        child: Container(
          margin: const EdgeInsets.all(4),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
              color: Colors.white12, borderRadius: BorderRadius.circular(16)),
          child: Column(children: [
            FittedBox(
              child: Text(value,
                  style: const TextStyle(
                      color: Colors.white, fontSize: 19, fontWeight: FontWeight.w800)),
            ),
            Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12)),
          ]),
        ),
      );

  Widget planInfo(Map sub, List<Map> meals, String now) {
    final start = DateTime.parse('${sub['startDate']}');
    final end = DateTime.parse('${sub['endDate']}');
    final total = end.difference(start).inDays + 1;
    final left = (end.difference(DateTime.parse(now)).inDays + 1).clamp(0, total);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: premiumCard(purples),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('✨ ACTIVE PLAN',
            style: TextStyle(color: Color(0xFFFFC38F), fontWeight: FontWeight.w800)),
        const SizedBox(height: 6),
        Text(_planNames[sub['planCode']] ?? '${sub['planCode']}',
            style: const TextStyle(
                color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800)),
        Text('Chef ${sub['chefName']}\n${sub['startDate']} to ${sub['endDate']}',
            style: const TextStyle(color: Colors.white70)),
        const SizedBox(height: 14),
        Row(children: [
          stat('$left/$total', 'Days left'),
          stat('${meals.where((m) => m['isOn'] != true).length}', 'Meals off'),
          stat('₹${sub['total']}', 'Plan amount'),
        ]),
        TextButton.icon(
          style: TextButton.styleFrom(foregroundColor: Colors.white),
          icon: const Icon(Icons.history_rounded),
          label: const Text('View history'),
          onPressed: () => open(const HistoryScreen()),
        ),
      ]),
    );
  }

  Widget tile(Map meal) {
    final on = meal['isOn'] == true;

    return GestureDetector(
      onTap: () => open(MealDetailScreen(mealId: '${meal['id']}')),
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(12),
        decoration: premiumCard(),
        child: Row(children: [
          MealImage(meal: meal),
          const SizedBox(width: 14),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('${meal['slot']}'.toUpperCase(),
                  style: const TextStyle(
                      color: orange, fontSize: 12, fontWeight: FontWeight.w800)),
              Text(mealTitle(meal),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
              const SizedBox(height: 6),
              Text(on ? '● ON' : '● OFF',
                  style: TextStyle(
                      fontWeight: FontWeight.w800,
                      color: on ? const Color(0xFF12A866) : Colors.red)),
            ]),
          ),
          Column(children: [
            if (meal['canChange'] == true)
              Switch(value: on, onChanged: (value) => toggleMeal(context, meal, value)),
            const Text('View ›',
                style: TextStyle(color: Color(0xFF5B2A91), fontWeight: FontWeight.w700)),
          ]),
        ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => ref.watch(myPlanProvider).when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, __) => Center(
          child: TextButton(
            onPressed: () => ref.invalidate(myPlanProvider),
            child: const Text('Could not load. Tap to retry.'),
          ),
        ),
        data: (data) {
          final sub = data['subscription'] as Map?;
          if (sub == null) {
            return Center(
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                const Text('You do not have an active plan.'),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: () => open(const ChoosePlanScreen()),
                  child: const Text('Explore Plans'),
                ),
                TextButton(
                  onPressed: () => open(const HistoryScreen()),
                  child: const Text('View history'),
                ),
              ]),
            );
          }

          final now = DateTime.now().toIso8601String().substring(0, 10);
          final meals = (sub['meals'] as List).cast<Map>();
          final todays = meals.where((m) => m['date'] == now).toList();

          final days = <String, List<Map>>{};
          for (final meal in meals) {
            if (showAll || (meal['date'] as String).compareTo(now) > 0) {
              days.putIfAbsent(meal['date'] as String, () => []).add(meal);
            }
          }
          final entries = showAll ? days.entries : days.entries.take(3);

          return RefreshIndicator(
            onRefresh: () => ref.refresh(myPlanProvider.future),
            child: ListView(padding: const EdgeInsets.all(16), children: [
              planInfo(sub, meals, now),
              heading("Today's meals"),
              if (todays.isEmpty)
                Text('No meals today. Your plan starts on ${sub['startDate']}.'),
              for (final meal in todays) tile(meal),
              heading('All my diet'),
              for (final day in entries) ...[
                Padding(
                  padding: const EdgeInsets.fromLTRB(4, 4, 4, 10),
                  child: Text('📅 ${day.key}',
                      style: const TextStyle(fontWeight: FontWeight.w700)),
                ),
                for (final meal in day.value) tile(meal),
              ],
              OutlinedButton(
                style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(50)),
                onPressed: () => setState(() => showAll = !showAll),
                child: Text(showAll ? 'Show less' : 'View all (${meals.length} meals)'),
              ),
            ]),
          );
        },
      );
}