import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_shared/flutter_shared.dart';
import 'plan_ui.dart';
import 'summary_screen.dart';

const _orange = Color(0xFFFF6B2C);
const _weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

class PersonalizedPlanScreen extends StatefulWidget {
  const PersonalizedPlanScreen(
      {super.key, required this.selection, required this.profile, required this.macros});
  final Map<String, dynamic> selection;
  final Map<String, dynamic> profile;
  final Map macros;

  @override
  State<PersonalizedPlanScreen> createState() => _PersonalizedPlanScreenState();
}

class _PersonalizedPlanScreenState extends State<PersonalizedPlanScreen> {
  late final Future<String> amount = loadAmount();

  Future<String> loadAmount() async {
    final s = widget.selection;
    try {
      final res = await api.post('/plans/quote', data: {
        'code': s['plan']['code'],
        'days': s['days'],
        'meals': s['meals'],
        'skipDays': s['skipDays'],
      });
      return '₹${res.data['total']}';
    } on DioException catch (e) {
      final body = e.response?.data;
      return body is Map ? '${body['message']}' : 'Cannot reach server.';
    }
  }

  Widget box(Widget child, {List<Color>? colors}) => Container(
        width: double.infinity,
        margin: const EdgeInsets.fromLTRB(18, 0, 18, 16),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: colors == null ? Colors.white : null,
          gradient: colors == null ? null : LinearGradient(colors: colors),
          borderRadius: BorderRadius.circular(24),
          boxShadow: const [
            BoxShadow(color: Color(0x14000000), blurRadius: 20, offset: Offset(0, 8)),
          ],
        ),
        child: child,
      );

  Widget heading(String text, [Color color = ink]) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Text(text,
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: color)),
      );

  Widget stat(String label, String value) => Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: const TextStyle(color: Colors.black45)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w700)),
        ]),
      );

  Widget macro(String value, String label) => Expanded(
        child: Column(children: [
          FittedBox(
            child: Text(value,
                style: const TextStyle(
                    fontSize: 24, fontWeight: FontWeight.w800, color: Colors.white)),
          ),
          Text(label, style: const TextStyle(color: Colors.white70)),
        ]),
      );

  Widget meal(IconData icon, String title, String food, double share) => box(
        Row(children: [
          Container(
            width: 62,
            height: 62,
            decoration: BoxDecoration(
              color: const Color(0xFFFFEFE5),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Icon(icon, color: _orange, size: 30),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
              Text(food, style: const TextStyle(color: Colors.black54)),
              Text('🔥 ${((widget.macros['calories'] as num) * share).round()} cal',
                  style: const TextStyle(color: _orange, fontWeight: FontWeight.w700)),
            ]),
          ),
        ]),
      );

  Widget workout(String day, String muscles) => box(
        Row(children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(day, style: const TextStyle(fontWeight: FontWeight.w800)),
              Text(muscles, style: const TextStyle(color: Colors.black54)),
            ]),
          ),
          const Text('60 min',
              style: TextStyle(color: _orange, fontWeight: FontWeight.w800)),
        ]),
      );

  Widget summary(String label, String value) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Row(children: [
          Text(label, style: const TextStyle(color: Colors.white70)),
          const SizedBox(width: 12),
          Expanded(
            child: Text(value,
                textAlign: TextAlign.right,
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
          ),
        ]),
      );

  Widget title(String text) =>
      Padding(padding: const EdgeInsets.fromLTRB(22, 4, 22, 0), child: heading(text));

  @override
  Widget build(BuildContext context) {
    final selection = widget.selection;
    final profile = widget.profile;
    final macros = widget.macros;
    final plan = selection['plan'] as Map;
    final days = selection['days'] as int;
    final skip = selection['skipDays'] as List;
    final deliveries = List.generate(days, (i) => DateTime.now().add(Duration(days: i + 1)))
        .where((date) => !skip.contains(date.weekday))
        .length;
    const goals = {'GAIN': 'Gain', 'LOSS': 'Loss', 'MAINTAIN': 'Maintain'};
    const foods = {'VEG': 'Veg', 'NON_VEG': 'Non-Veg', 'VEGAN': 'Vegan', 'EGG': 'Eggetarian'};

    return AnnotatedRegion(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: cream,
        body: ListView(padding: EdgeInsets.zero, children: [
          const PurpleHeader(
            title: 'Your Personalized Plan',
            subtitle: 'Review your custom health journey',
          ),
          const SizedBox(height: 20),
          box(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            heading('👤 Your Profile'),
            Row(children: [
              stat('Goal', goals[profile['goal']] ?? '-'),
              stat('Preference', foods[profile['food']] ?? '-'),
            ]),
            const SizedBox(height: 12),
            Row(children: [
              stat('Height', '${profile['heightCm']} cm'),
              stat('Weight', '${profile['weightKg']} kg'),
            ]),
          ])),
          box(
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              heading('🔥 Daily Macros Target', Colors.white),
              Row(children: [
                macro('${macros['calories']}', 'Calories'),
                macro('${macros['protein']}g', 'Protein'),
                macro('${macros['carbs']}g', 'Carbs'),
                macro('${macros['fats']}g', 'Fats'),
              ]),
              const SizedBox(height: 14),
              const Text(
                'Estimates only, not validated by a dietitian and not dietary advice.',
                style: TextStyle(color: Colors.white, fontSize: 12),
              ),
            ]),
            colors: const [Color(0xFF12A866), Color(0xFF3FCB8E)],
          ),
          box(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            heading('👨‍🍳 Your chef'),
            Text('${selection['chefName']}'),
          ])),
          title('🍽️ Sample Daily Meal Plan'),
          meal(Icons.breakfast_dining_rounded, 'Breakfast',
              'Oats with Nuts, Banana, Green Tea', 0.25),
          meal(Icons.rice_bowl_rounded, 'Lunch', 'Brown Rice, Dal, Veggie Curry, Salad', 0.35),
          meal(Icons.dinner_dining_rounded, 'Dinner', 'Roti, Paneer, Mixed Vegetables', 0.30),
          const Padding(
            padding: EdgeInsets.fromLTRB(22, 0, 22, 16),
            child: Text(
              'Sample vegetarian menu. Deliveries follow the meal slots you selected.',
              style: TextStyle(fontSize: 12, color: Colors.black45),
            ),
          ),
          title('🏋️ Weekly Gym Schedule'),
          workout('Monday', 'Chest & Triceps'),
          workout('Wednesday', 'Back & Biceps'),
          workout('Friday', 'Legs & Shoulders'),
          box(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            heading("What's Included"),
            for (final item in [
              'Personalized meal planning',
              'Daily fresh homemade food',
              'Custom gym workout plans',
              if (plan['code'] == 'premium') 'Personal dietitian consultation',
              if (plan['code'] == 'premium') 'Dedicated gym trainer',
              'Progress tracking & analytics',
            ])
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(children: [
                  const Icon(Icons.check_circle_rounded, size: 20, color: Color(0xFF12A866)),
                  const SizedBox(width: 10),
                  Expanded(child: Text(item)),
                ]),
              ),
          ])),
          box(
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              heading('📅 Plan Summary', Colors.white),
              summary('Plan Type', '${plan['name']}'),
              summary('Duration', '$days days'),
              summary('Meal slots', (selection['meals'] as List).join(' + ')),
              summary('Skip days',
                  skip.isEmpty ? 'None' : skip.map((d) => _weekdays[(d as int) - 1]).join(', ')),
              summary('Delivery days', '$deliveries of $days'),
              const Divider(color: Colors.white24),
              FutureBuilder(
                future: amount,
                builder: (_, snapshot) =>
                    summary('Total Amount', snapshot.data ?? 'Calculating...'),
              ),
              const Text('Food only. Gym and trainer fees: to be decided.',
                  style: TextStyle(color: Colors.white70, fontSize: 12)),
            ]),
            colors: const [Color(0xFF5B25A8), Color(0xFF9160D8)],
          ),
          const SizedBox(height: 8),
        ]),
        bottomNavigationBar: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: GradientButton(
              label: '💳 Proceed to Payment',
              colors: const [Color(0xFFFF7A2F), Color(0xFFFF5A2C)],
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => SummaryScreen(selection: selection)),
              ),
            ),
          ),
        ),
      ),
    );
  }
}