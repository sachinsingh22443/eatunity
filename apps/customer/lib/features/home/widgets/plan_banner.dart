import 'package:flutter/material.dart';
import '../../plans/choose_plan_screen.dart';
class PlanBanner extends StatelessWidget {
  const PlanBanner({super.key});

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: const LinearGradient(colors: [Color(0xFF2A0845), Color(0xFF7B2FB5)]),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('🌿 Fit & Fresh Plan', style: TextStyle(color: Colors.white70)),
            const SizedBox(height: 10),
            const Text('Eat Healthy\nLive Healthy',
                style: TextStyle(
                    fontSize: 26, fontWeight: FontWeight.w800, color: Colors.white)),
            const Text('Diet + Gym + Trainer packages',
                style: TextStyle(color: Colors.white)),
            const SizedBox(height: 14),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: const Color(0xFFFF7A18)),
              onPressed: () => Navigator.push(
  context,
  MaterialPageRoute(builder: (_) => const ChoosePlanScreen()),
),
              child: const Text('Explore Plans →'),
            ),
          ],
        ),
      );
}