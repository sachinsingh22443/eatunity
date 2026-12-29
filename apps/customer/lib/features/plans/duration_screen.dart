import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'chef_select_screen.dart';
import 'plan_ui.dart';

const _days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
const _orange = [Color(0xFFFF8A3D), Color(0xFFFF5A2C)];

class DurationScreen extends StatefulWidget {
  const DurationScreen({super.key, required this.plan});
  final Map plan;

  @override
  State<DurationScreen> createState() => _DurationScreenState();
}

class _DurationScreenState extends State<DurationScreen> {
  final meals = {'Lunch', 'Dinner'};
  final skipped = <int>{}; // 1 = Monday

  int deliveryDays(int total) =>
      List.generate(total, (i) => DateTime.now().add(Duration(days: i + 1)))
          .where((date) => !skipped.contains(date.weekday))
          .length;

  void openChefs(int days) => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ChefSelectScreen(selection: {
            'plan': widget.plan,
            'days': days,
            'meals': meals.toList(),
            'skipDays': skipped.toList(),
          }),
        ),
      );

  BoxDecoration get white => BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(color: Color(0x12000000), blurRadius: 22, offset: Offset(0, 8)),
        ],
      );

  Widget meal(String name, String time, IconData icon) {
    final on = meals.contains(name);
    final text = on ? Colors.white : Colors.black54;

    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() {
          if (!on) {
            meals.add(name);
          } else if (meals.length > 1) {
            meals.remove(name);
          }
        }),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          margin: const EdgeInsets.all(5),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            gradient: on ? const LinearGradient(colors: _orange) : null,
            color: on ? null : const Color(0xFFF4F1F6),
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Icon(icon, color: text),
            const SizedBox(height: 8),
            Text(name,
                style: TextStyle(color: text, fontSize: 16, fontWeight: FontWeight.w800)),
            Text(time, style: TextStyle(color: text, fontSize: 12)),
            const SizedBox(height: 6),
            Text(on ? '✓ Included' : 'Not included',
                style: TextStyle(color: text, fontSize: 12, fontWeight: FontWeight.w700)),
          ]),
        ),
      ),
    );
  }

  Widget duration(String title, int days, dynamic price, IconData icon, List<Color> colors) =>
      Container(
        margin: const EdgeInsets.only(bottom: 14),
        decoration: white,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: BorderRadius.circular(24),
            onTap: () => openChefs(days),
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Row(children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(colors: colors),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Icon(icon, color: Colors.white, size: 28),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(title,
                        style: const TextStyle(
                            fontSize: 17, fontWeight: FontWeight.w800, color: ink)),
                    Text('$days days of healthy meals',
                        style: const TextStyle(color: Colors.black54)),
                    Text('${deliveryDays(days)} delivery days',
                        style: const TextStyle(color: Colors.black45, fontSize: 12)),
                    const SizedBox(height: 4),
                    Text(price == null ? 'Price: not available yet' : '₹$price',
                        style: const TextStyle(fontWeight: FontWeight.w700)),
                  ]),
                ),
                const Icon(Icons.arrow_forward_rounded, color: Colors.black38),
              ]),
            ),
          ),
        ),
      );

  Widget info(String emoji, String title, String text) => Container(
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          color: const Color(0xFFF6EFFA),
          borderRadius: BorderRadius.circular(18),
        ),
        child: ListTile(
          leading: Text(emoji, style: const TextStyle(fontSize: 28)),
          title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
          subtitle: Text(text),
        ),
      );

  @override
  Widget build(BuildContext context) => AnnotatedRegion(
        value: SystemUiOverlayStyle.light,
        child: Scaffold(
          backgroundColor: cream,
          body: ListView(padding: EdgeInsets.zero, children: [
            const PurpleHeader(
              title: 'Select Duration',
              subtitle: 'Choose how long you want to commit',
            ),
            Padding(
              padding: const EdgeInsets.all(18),
              child: Column(children: [
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: white,
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const Text('Your meal schedule',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                    const Text('Pick the meals you want and any weekday we should skip.',
                        style: TextStyle(color: Colors.black54)),
                    const SizedBox(height: 12),
                    Row(children: [
                      meal('Lunch', '12:30 – 2:00 PM', Icons.wb_sunny_rounded),
                      meal('Dinner', '7:30 – 9:00 PM', Icons.nightlight_round),
                    ]),
                    const SizedBox(height: 14),
                    const Text('Skip days', style: TextStyle(fontWeight: FontWeight.w700)),
                    Wrap(spacing: 8, children: [
                      for (var day = 1; day <= 7; day++)
                        FilterChip(
                          label: Text(_days[day - 1]),
                          shape: const StadiumBorder(),
                          selectedColor: const Color(0xFFFFE3D3),
                          selected: skipped.contains(day),
                          onSelected: (on) => setState(() {
                            if (!on) {
                              skipped.remove(day);
                            } else if (skipped.length < 6) {
                              skipped.add(day);
                            }
                          }),
                        ),
                    ]),
                    Text(
                      'Skipping: ${skipped.isEmpty ? 'None' : skipped.map((d) => _days[d - 1]).join(', ')}. '
                      'About ${deliveryDays(30)} of the next 30 days will have deliveries.',
                      style: const TextStyle(fontSize: 12, color: Colors.black45),
                    ),
                  ]),
                ),
                const SizedBox(height: 18),
                duration('Weekly Plan', 7, widget.plan['priceWeekly'], Icons.bolt_rounded,
                    const [Color(0xFF12A866), Color(0xFF3FCB8E)]),
                duration('15-Day Plan', 15, widget.plan['price15Days'],
                    Icons.trending_up_rounded, _orange),
                duration('Monthly Plan', 30, widget.plan['priceMonthly'],
                    Icons.calendar_month_rounded,
                    const [Color(0xFF5B25A8), Color(0xFF9160D8)]),
                const SizedBox(height: 4),
                info('🎁', 'Flexible Plans', 'Pause, skip, or cancel anytime'),
                info('🔒', 'Secure Payment', '100% secure transactions with instant confirmation'),
              ]),
            ),
          ]),
        ),
      );
}