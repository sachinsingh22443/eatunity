import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'duration_screen.dart';
import 'plan_ui.dart';

// code: (title, emoji, tagline, what's included)
const _info = {
  'normal': (
    'Normal Diet Plan',
    '🥗',
    'Healthy meals delivered daily',
    ['Chef-prepared meals', 'Nutritional tracking'],
  ),
  'gym': (
    'Diet + Gym Plan',
    '💪',
    'Fuel your fitness journey',
    ['Chef-prepared meals', 'Gym membership', 'Workout plans', 'Progress tracking'],
  ),
  'premium': (
    'Complete Fitness Combo',
    '🏆',
    'Your all-in-one transformation package',
    [
      'Chef-prepared meals',
      'Gym membership',
      'Personal trainer',
      'Dietitian consultation',
      'Progress tracking',
      'Premium support',
    ],
  ),
};

class PlanDetailsScreen extends StatelessWidget {
  const PlanDetailsScreen({super.key, required this.plan, required this.color});
  final Map plan;
  final Color color;

  Widget box(String title, List<Widget> children, [Color fill = Colors.white]) => Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 18),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: fill,
          borderRadius: BorderRadius.circular(24),
          boxShadow: const [
            BoxShadow(color: Color(0x12000000), blurRadius: 22, offset: Offset(0, 8)),
          ],
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: ink)),
          const SizedBox(height: 12),
          ...children,
        ]),
      );

  Widget point(String text, IconData icon) => Padding(
        padding: const EdgeInsets.only(bottom: 11),
        child: Row(children: [
          CircleAvatar(
              radius: 11,
              backgroundColor: color,
              child: Icon(icon, size: 14, color: Colors.white)),
          const SizedBox(width: 12),
          Expanded(child: Text(text)),
        ]),
      );

  @override
  Widget build(BuildContext context) {
    final style = planStyles[plan['code']] ?? planStyles['normal']!;
    final (title, emoji, tagline, included) = _info[plan['code']] ?? _info['normal']!;
    final price = plan['priceWeekly'];

    return AnnotatedRegion(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: cream,
        body: ListView(padding: EdgeInsets.zero, children: [
          Container(
            padding: EdgeInsets.fromLTRB(20, MediaQuery.paddingOf(context).top + 8, 20, 32),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF3B0A63), Color(0xFF6B2A9E), Color(0xFFA247B5)],
              ),
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(36)),
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              IconButton.filledTonal(
                style: IconButton.styleFrom(
                    backgroundColor: Colors.white24, foregroundColor: Colors.white),
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.arrow_back_rounded),
              ),
              if (plan['code'] == 'premium')
                const Chip(label: Text('⚡ MOST POPULAR')),
              Text(emoji, style: const TextStyle(fontSize: 56)),
              Text(title,
                  style: const TextStyle(
                      fontSize: 29, fontWeight: FontWeight.w800, color: Colors.white)),
              const SizedBox(height: 6),
              Text(tagline, style: const TextStyle(color: Colors.white70, fontSize: 16)),
              const SizedBox(height: 12),
              Text(price == null ? 'Price: not available yet' : 'From ₹$price / week',
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.all(18),
            child: Column(children: [
              box('About This Plan', [Text('${plan['about']}')]),
              box("What's Included", [
                LayoutBuilder(
                  builder: (_, size) => Wrap(spacing: 10, runSpacing: 10, children: [
                    for (final item in included)
                      Container(
                        width: (size.maxWidth - 10) / 2,
                        height: 62,
                        alignment: Alignment.center,
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(colors: style.colors),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Text(item,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                                color: Colors.white, fontWeight: FontWeight.w600)),
                      ),
                  ]),
                ),
              ]),
              box('All Features', [
                for (final item in plan['features'] as List)
                  point('$item', Icons.check_rounded),
              ]),
              box('Awaiting confirmation', [
                const Text(
                  'These were described for this plan but are not confirmed. Do not rely on them until they are approved and available.',
                  style: TextStyle(color: Colors.black54),
                ),
                const SizedBox(height: 12),
                for (final item in plan['pending'] as List)
                  point('$item', Icons.schedule_rounded),
              ]),
              box('About these plan details', const [
                Text(
                  'Plan features describe the intended plan. Pricing, delivery terms, support hours, cancellation terms and results are not confirmed yet, so none are promised here.',
                  style: TextStyle(color: Colors.black54),
                ),
              ], const Color(0xFFFFF4EA)),
            ]),
          ),
        ]),
        bottomNavigationBar: Container(
          color: Colors.white,
          padding: const EdgeInsets.fromLTRB(18, 14, 18, 10),
          child: SafeArea(
            top: false,
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              GradientButton(
                label: 'Choose Duration  ›',
                colors: style.colors,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => DurationScreen(plan: plan)),
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Choosing a duration does not create a subscription or charge anything.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 11, color: Colors.black45),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}