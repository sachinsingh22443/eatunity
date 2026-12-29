import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'plan_details_screen.dart';
import 'plan_ui.dart';
import 'plans_provider.dart';

class ChoosePlanScreen extends ConsumerWidget {
  const ChoosePlanScreen({super.key});

  Widget card(BuildContext context, Map plan) {
    final style = planStyles[plan['code']] ?? planStyles['normal']!;
    final color = style.colors.first;
    final popular = plan['isPopular'] == true;
    final price = plan['priceWeekly'];

    return Stack(clipBehavior: Clip.none, children: [
      Container(
        margin: const EdgeInsets.fromLTRB(18, 0, 18, 24),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(26),
          border: Border.all(
              color: popular ? color : Colors.transparent, width: 1.5),
          boxShadow: [
            BoxShadow(
                color: color.withValues(alpha: 0.14),
                blurRadius: 28,
                offset: const Offset(0, 12)),
          ],
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(
              width: 58,
              height: 58,
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: style.colors),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Icon(style.icon, color: Colors.white, size: 30),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('${plan['name']} ${style.emoji}',
                    style: const TextStyle(
                        fontSize: 19, fontWeight: FontWeight.w800, color: ink)),
                const SizedBox(height: 4),
                Text('${plan['subtitle']}',
                    style: const TextStyle(color: Colors.black54)),
              ]),
            ),
          ]),
          const SizedBox(height: 14),
          Text(price == null ? 'Price: not available yet' : 'From ₹$price / week',
              style: TextStyle(fontWeight: FontWeight.w700, color: color)),
          const SizedBox(height: 14),
          for (final text in style.highlights)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(children: [
                CircleAvatar(
                  radius: 10,
                  backgroundColor: color.withValues(alpha: 0.12),
                  child: Icon(Icons.check_rounded, size: 14, color: color),
                ),
                const SizedBox(width: 10),
                Expanded(child: Text(text)),
              ]),
            ),
          if (style.awaiting != null)
            Text(style.awaiting!,
                style: const TextStyle(fontSize: 12, color: Colors.black45)),
          const SizedBox(height: 14),
          GradientButton(
            label: 'Select Plan',
            colors: style.colors,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (_) => PlanDetailsScreen(plan: plan, color: color)),
            ),
          ),
        ]),
      ),
      if (popular)
        Positioned(
          top: -13,
          left: 0,
          right: 0,
          child: Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: style.colors),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Text('✨ MOST POPULAR',
                  style: TextStyle(
                      color: Colors.white, fontSize: 12, fontWeight: FontWeight.w800)),
            ),
          ),
        ),
    ]);
  }

  // Cards ek-ek karke neeche se aate hain
  Widget appear(int index, Widget child) => TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: Duration(milliseconds: 450 + index * 180),
        curve: Curves.easeOutCubic,
        builder: (_, value, child) => Opacity(
          opacity: value,
          child: Transform.translate(offset: Offset(0, 40 * (1 - value)), child: child),
        ),
        child: child,
      );

  @override
  Widget build(BuildContext context, WidgetRef ref) => AnnotatedRegion(
        value: SystemUiOverlayStyle.light,
        child: Scaffold(
          backgroundColor: cream,
          body: ListView(padding: EdgeInsets.zero, children: [
            const PurpleHeader(
              title: 'Choose Your Plan',
              subtitle: 'Select the perfect plan for your fitness journey',
            ),
            const SizedBox(height: 28),
            ...ref.watch(plansProvider).when(
                  loading: () => [const Center(child: CircularProgressIndicator())],
                  error: (_, _) => [
                    Center(
                      child: TextButton(
                        onPressed: () => ref.invalidate(plansProvider),
                        child: const Text('Could not load. Tap to retry.'),
                      ),
                    ),
                  ],
                  data: (plans) => [
                    for (final (index, plan) in plans.indexed)
                      appear(index, card(context, plan as Map)),
                    const Padding(
                      padding: EdgeInsets.fromLTRB(28, 0, 28, 32),
                      child: Text(
                        "Prices and service terms aren't final yet. Choosing a plan doesn't create a subscription or charge anything.",
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.black45),
                      ),
                    ),
                  ],
                ),
          ]),
        ),
      );
}