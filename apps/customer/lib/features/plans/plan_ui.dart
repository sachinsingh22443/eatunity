import 'package:flutter/material.dart';

const cream = Color(0xFFFFF8F5);
const ink = Color(0xFF1C1426);

class PlanStyle {
  const PlanStyle(this.icon, this.emoji, this.colors, this.highlights, [this.awaiting]);
  final IconData icon;
  final String emoji;
  final List<Color> colors;
  final List<String> highlights;
  final String? awaiting;
}

const planStyles = {
  'normal': PlanStyle(Icons.rice_bowl_rounded, '🥗', [Color(0xFF12A866), Color(0xFF3FCB8E)], [
    'Personalized meal plans',
    'Calorie tracking',
    'Verified home chefs',
    'Daily fresh delivery',
    'Nutritional consultation',
  ]),
  'gym': PlanStyle(Icons.fitness_center_rounded, '💪', [Color(0xFFFF7427), Color(0xFFFFA05C)], [
    'Everything in Normal Diet',
    'Customized gym workout plans',
    'Protein-rich meal options',
    'Weekly progress tracking',
    'Fitness goal monitoring',
  ]),
  'premium': PlanStyle(Icons.groups_rounded, '⭐', [Color(0xFF5B25A8), Color(0xFF9160D8)], [
    'Everything in Gym + Diet',
    'Personal dietitian consultation',
    'Dedicated gym trainer',
    'Body composition analysis',
  ], 'Awaiting confirmation: Video call sessions (2x/week), 24/7 WhatsApp support'),
};

class PurpleHeader extends StatelessWidget {
  const PurpleHeader({super.key, required this.title, required this.subtitle});
  final String title, subtitle;

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: EdgeInsets.fromLTRB(20, MediaQuery.paddingOf(context).top + 8, 20, 30),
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
          const SizedBox(height: 14),
          Text(title,
              style: const TextStyle(
                  fontSize: 30, fontWeight: FontWeight.w800, color: Colors.white)),
          const SizedBox(height: 6),
          Text(subtitle, style: const TextStyle(color: Colors.white70)),
        ]),
      );
}

class GradientButton extends StatelessWidget {
  const GradientButton(
      {super.key, required this.label, required this.colors, required this.onTap});
  final String label;
  final List<Color> colors;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: colors),
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
                color: colors.first.withValues(alpha: 0.35),
                blurRadius: 16,
                offset: const Offset(0, 8)),
          ],
        ),
        child: TextButton(
          onPressed: onTap,
          style: TextButton.styleFrom(
              foregroundColor: Colors.white, minimumSize: const Size.fromHeight(54)),
          child: Text(label,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
        ),
      );
}