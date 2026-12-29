import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_shared/flutter_shared.dart';
import 'personalized_plan_screen.dart';
import 'plan_ui.dart';

const _orange = [Color(0xFFFF8A3D), Color(0xFFFF5A2C)];

class DetailsScreen extends StatefulWidget {
  const DetailsScreen({super.key, required this.selection});
  final Map<String, dynamic> selection;

  @override
  State<DetailsScreen> createState() => _DetailsScreenState();
}

class _DetailsScreenState extends State<DetailsScreen> {
  final name = TextEditingController();
  final age = TextEditingController();
  final height = TextEditingController();
  final weight = TextEditingController();
  final budget = TextEditingController();
  final address = TextEditingController();
  String? gender, goal, food, time;
  bool loading = false;

  @override
  void dispose() {
    for (final c in [name, age, height, weight, budget, address]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> submit() async {
    setState(() => loading = true);
    final profile = {
      'fullName': name.text.trim(),
      'age': int.tryParse(age.text),
      'gender': gender,
      'heightCm': int.tryParse(height.text),
      'weightKg': int.tryParse(weight.text),
      'goal': goal,
      'food': food,
      'dailyBudget': int.tryParse(budget.text),
      'deliveryTime': time,
      'address': address.text.trim(),
    };
    try {
      final res = await api.put('/profile/health', data: profile);
      if (!mounted) return;
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => PersonalizedPlanScreen(
              selection: widget.selection, profile: profile, macros: res.data as Map),
        ),
      );
    } on DioException catch (e) {
      if (!mounted) return;
      final body = e.response?.data;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(body is Map ? '${body['message']}' : 'Cannot reach server.')));
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  InputDecoration deco(String hint) => InputDecoration(
        hintText: hint,
        filled: true,
        fillColor: Colors.white,
        enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: const BorderSide(color: Color(0xFFE8E0EF), width: 1.5)),
        focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: const BorderSide(color: Color(0xFFFF6B2C), width: 1.5)),
      );

  Widget labelled(IconData icon, String label, Widget child) => Padding(
        padding: const EdgeInsets.only(bottom: 18),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Icon(icon, size: 18, color: Colors.black54),
            const SizedBox(width: 8),
            Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
          ]),
          const SizedBox(height: 8),
          child,
        ]),
      );

  Widget input(TextEditingController c, String hint, {bool number = false, int lines = 1}) =>
      TextField(
        controller: c,
        maxLines: lines,
        keyboardType: number ? TextInputType.number : null,
        inputFormatters: number ? [FilteringTextInputFormatter.digitsOnly] : null,
        decoration: deco(hint),
      );

  Widget dropdown(String hint, Map<String, String> options, void Function(String?) pick) =>
      DropdownButtonFormField<String>(
        isExpanded: true,
        decoration: deco(hint),
        items: [
          for (final e in options.entries)
            DropdownMenuItem(value: e.key, child: Text(e.value)),
        ],
        onChanged: (v) => setState(() => pick(v)),
      );

  Widget option(String key, String emoji, String label, String? value,
      void Function(String) pick) {
    final on = key == value;
    return GestureDetector(
      onTap: () => setState(() => pick(key)),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          gradient: on ? const LinearGradient(colors: _orange) : null,
          color: on ? null : Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: on ? Colors.transparent : const Color(0xFFE8E0EF)),
        ),
        child: Column(children: [
          Text(emoji, style: const TextStyle(fontSize: 26)),
          const SizedBox(height: 4),
          Text(label,
              style: TextStyle(
                  color: on ? Colors.white : ink, fontWeight: FontWeight.w600)),
        ]),
      ),
    );
  }

  Widget row(List<Widget> children) => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final (i, child) in children.indexed) ...[
            if (i > 0) const SizedBox(width: 12),
            Expanded(child: child),
          ],
        ],
      );

  @override
  Widget build(BuildContext context) {
    Widget goalCard(String k, String e, String l) => option(k, e, l, goal, (v) => goal = v);
    Widget foodCard(String k, String e, String l) => option(k, e, l, food, (v) => food = v);

    return AnnotatedRegion(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: cream,
        body: SingleChildScrollView(
          child: Column(children: [
            const PurpleHeader(
                title: 'Your Details', subtitle: 'Help us personalize your plan'),
            Padding(
              padding: const EdgeInsets.all(18),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                labelled(Icons.person_outline, 'Full Name', input(name, 'Enter your name')),
                row([
                  labelled(Icons.calendar_today_outlined, 'Age',
                      input(age, '25', number: true)),
                  labelled(
                      Icons.group_outlined,
                      'Gender',
                      dropdown(
                          'Select',
                          {'MALE': 'Male', 'FEMALE': 'Female', 'OTHER': 'Other'},
                          (v) => gender = v)),
                ]),
                row([
                  labelled(Icons.straighten, 'Height (cm)',
                      input(height, '170', number: true)),
                  labelled(Icons.monitor_weight_outlined, 'Weight (kg)',
                      input(weight, '70', number: true)),
                ]),
                labelled(
                    Icons.track_changes,
                    'Fitness Goal',
                    row([
                      goalCard('GAIN', '💪', 'Gain'),
                      goalCard('LOSS', '🔥', 'Loss'),
                      goalCard('MAINTAIN', '⚖️', 'Maintain'),
                    ])),
                labelled(
                    Icons.restaurant,
                    'Food Preference',
                    Column(children: [
                      row([
                        foodCard('VEG', '🥗', 'Vegetarian'),
                        foodCard('NON_VEG', '🍗', 'Non-Veg'),
                      ]),
                      const SizedBox(height: 12),
                      row([
                        foodCard('VEGAN', '🌱', 'Vegan'),
                        foodCard('EGG', '🥚', 'Eggetarian'),
                      ]),
                    ])),
                labelled(Icons.currency_rupee, 'Daily Budget (₹)',
                    input(budget, '200', number: true)),
                labelled(
                    Icons.schedule,
                    'Delivery Time Preference',
                    dropdown(
                        'Select time',
                        {
                          'BREAKFAST': 'Breakfast (7-9 AM)',
                          'LUNCH': 'Lunch (12:30-2 PM)',
                          'DINNER': 'Dinner (7:30-9 PM)',
                        },
                        (v) => time = v)),
                labelled(Icons.location_on_outlined, 'Delivery Address',
                    input(address, 'Enter your complete address', lines: 3)),
                AbsorbPointer(
                  absorbing: loading,
                  child: GradientButton(
                    label: loading ? 'Please wait...' : 'Generate My Plan →',
                    colors: _orange,
                    onTap: submit,
                  ),
                ),
              ]),
            ),
          ]),
        ),
      ),
    );
  }
}