import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_shared/flutter_shared.dart';
import 'my_plan_provider.dart';

const orange = Color(0xFFFF6B2C);
const purples = [Color(0xFF3B0A63), Color(0xFFA247B5)];

BoxDecoration premiumCard([List<Color>? colors]) => BoxDecoration(
      color: colors == null ? Colors.white : null,
      gradient: colors == null ? null : LinearGradient(colors: colors),
      borderRadius: BorderRadius.circular(24),
      boxShadow: const [
        BoxShadow(color: Color(0x183B0A63), blurRadius: 24, offset: Offset(0, 10)),
      ],
    );

String mealTitle(Map meal) => '${meal['items']}'.split(', ').take(2).join(', ');

class MealImage extends StatelessWidget {
  const MealImage({super.key, required this.meal, this.width = 84, this.height = 84});
  final Map meal;
  final double width, height;

  @override
  Widget build(BuildContext context) {
    final file = mealTitle(meal).toLowerCase().replaceAll(RegExp('[^a-z0-9]+'), '-');
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: Image.network(
        '${api.options.baseUrl}/images/$file.jpg',
        width: width,
        height: height,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => Container(
          width: width,
          height: height,
          decoration: const BoxDecoration(
              gradient: LinearGradient(colors: [Color(0xFFFFE3D3), Color(0xFFFFF4EC)])),
          child: const Icon(Icons.restaurant_rounded, color: orange, size: 34),
        ),
      ),
    );
  }
}

Future<void> toggleMeal(BuildContext context, Map meal, bool isOn) async {
  final messenger = ScaffoldMessenger.of(context);
  final container = ProviderScope.containerOf(context);
  try {
    final res = await api.patch('/subscriptions/meals/${meal['id']}', data: {'isOn': isOn});
    messenger.showSnackBar(SnackBar(content: Text('${res.data['message']}')));
  } on DioException catch (e) {
    final body = e.response?.data;
    messenger.showSnackBar(
        SnackBar(content: Text(body is Map ? '${body['message']}' : 'Cannot reach server.')));
  }
  container.invalidate(myPlanProvider);
}

class MealDetailScreen extends ConsumerWidget {
  const MealDetailScreen({super.key, required this.mealId});
  final String mealId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sub = ref.watch(myPlanProvider).value?['subscription'] as Map?;
    final found = (sub?['meals'] as List? ?? []).cast<Map>().where((m) => m['id'] == mealId);
    if (found.isEmpty) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final meal = found.first;

    return Scaffold(
      backgroundColor: const Color(0xFFFFF8F5),
      appBar: AppBar(backgroundColor: const Color(0xFFFFF8F5), title: const Text('Meal details')),
      body: ListView(padding: const EdgeInsets.all(18), children: [
        MealImage(meal: meal, width: double.infinity, height: 230),
        const SizedBox(height: 18),
        Text(mealTitle(meal),
            style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800)),
        const SizedBox(height: 4),
        Text('${meal['slot']} · ${meal['date']} · 🔥 ${meal['calories']} cal',
            style: const TextStyle(color: Colors.black54)),
        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: premiumCard(),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('What is included',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            for (final item in '${meal['items']}'.split(', '))
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Row(children: [
                  const Icon(Icons.check_circle_rounded, color: Color(0xFF12A866), size: 20),
                  const SizedBox(width: 10),
                  Expanded(child: Text(item)),
                ]),
              ),
          ]),
        ),
        const SizedBox(height: 16),
        Container(
          decoration: premiumCard(),
          child: meal['canChange'] == true
              ? SwitchListTile(
                  title: Text(meal['isOn'] == true ? 'Meal is ON' : 'Meal is OFF'),
                  subtitle: const Text('You can change today’s meal before cut-off'),
                  value: meal['isOn'] == true,
                  onChanged: (value) => toggleMeal(context, meal, value),
                )
              : ListTile(
                  leading: const Icon(Icons.lock_outline_rounded),
                  title: Text(meal['isOn'] == true ? 'Meal is ON' : 'Meal is OFF'),
                  subtitle: const Text('View only'),
                ),
        ),
        const SizedBox(height: 14),
        const Text('Sample menu. Your chef’s actual menu will appear here later.',
            style: TextStyle(color: Colors.black45, fontSize: 12)),
      ]),
    );
  }
}