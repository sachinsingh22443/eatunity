import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'chef_select_screen.dart';
import 'choose_plan_screen.dart';
import 'plan_ui.dart';

const _days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

class SummaryScreen extends StatelessWidget {
  const SummaryScreen({super.key, required this.selection});
  final Map<String, dynamic> selection;

  Widget box(String title, List<Widget> children) => Container(
        width: double.infinity,
        margin: const EdgeInsets.fromLTRB(18, 0, 18, 16),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          boxShadow: const [
            BoxShadow(color: Color(0x12000000), blurRadius: 20, offset: Offset(0, 8)),
          ],
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: ink)),
          const SizedBox(height: 8),
          ...children,
        ]),
      );

  Widget outlined(String label, VoidCallback onTap) => Padding(
        padding: const EdgeInsets.only(top: 10),
        child: OutlinedButton(
          style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(46)),
          onPressed: onTap,
          child: Text(label),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final skipped =
        (selection['skipDays'] as List).map((d) => _days[(d as int) - 1]).join(', ');

    return AnnotatedRegion(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: cream,
        body: ListView(padding: EdgeInsets.zero, children: [
          const OrangeHeader(title: '💳 Payment'),
          Container(
            margin: const EdgeInsets.all(18),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFFFFEFE5),
              border: Border.all(color: orangeColors.first),
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Text(
              'Not connected yet: subscription payments can’t be taken yet, so no subscription will be created and nothing will be charged.',
            ),
          ),
          box('Your plan', [
            Text('${selection['plan']['name']}'),
            Text('${selection['days']}-Day Plan',
                style: const TextStyle(color: Colors.black54)),
          ]),
          box('👨‍🍳 Your chef', [Text('${selection['chefName']}')]),
          box('Meal schedule', [
            Text('Meals: ${(selection['meals'] as List).join(' + ')}'),
            Text('Skip days: ${skipped.isEmpty ? 'None' : skipped}'),
          ]),
          box('Total', const [
            Text('Not available yet'),
            Text('Subscription pricing hasn’t been set up, so no amount is shown.',
                style: TextStyle(color: Colors.black54)),
          ]),
          box('What you can do now', [
            const Text(
                'Nothing is saved to an account and no subscription exists. You can change your choices or go back to where you started.',
                style: TextStyle(color: Colors.black54)),
            outlined(
              'Choose a different plan',
              () => Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const ChoosePlanScreen()),
                (route) => route.isFirst,
              ),
            ),
            outlined(
              'Help & support',
              () => ScaffoldMessenger.of(context)
                  .showSnackBar(const SnackBar(content: Text('Help is coming soon'))),
            ),
            outlined('Back to Home',
                () => Navigator.popUntil(context, (route) => route.isFirst)),
          ]),
        ]),
        bottomNavigationBar: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Opacity(
              opacity: 0.45,
              child: AbsorbPointer(
                child: GradientButton(label: '💳 Pay', colors: orangeColors, onTap: () {}),
              ),
            ),
          ),
        ),
      ),
    );
  }
}