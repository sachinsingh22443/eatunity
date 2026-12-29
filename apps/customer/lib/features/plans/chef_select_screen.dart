import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../home/providers/home_provider.dart';
import 'details_screen.dart';
import 'plan_ui.dart';
import 'summary_screen.dart';

const orangeColors = [Color(0xFFFF7A2F), Color(0xFFFF9E5E)];

class OrangeHeader extends StatelessWidget {
  const OrangeHeader({super.key, required this.title, this.subtitle});
  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: EdgeInsets.fromLTRB(20, MediaQuery.paddingOf(context).top + 10, 20, 26),
        decoration: const BoxDecoration(
          gradient: LinearGradient(colors: orangeColors),
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          IconButton.filledTonal(
            style: IconButton.styleFrom(
                backgroundColor: Colors.white24, foregroundColor: Colors.white),
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.arrow_back_rounded),
          ),
          const SizedBox(height: 16),
          Text(title,
              style: const TextStyle(
                  fontSize: 26, fontWeight: FontWeight.w800, color: Colors.white)),
          if (subtitle != null) Text(subtitle!, style: const TextStyle(color: Colors.white)),
        ]),
      );
}

class ChefSelectScreen extends ConsumerStatefulWidget {
  const ChefSelectScreen({super.key, required this.selection});
  final Map<String, dynamic> selection;

  @override
  ConsumerState<ChefSelectScreen> createState() => _ChefSelectScreenState();
}

class _ChefSelectScreenState extends ConsumerState<ChefSelectScreen> {
  Map? chef;

  void next() {
    final selection = {
      ...widget.selection,
      'chefId': chef!['id'],
      'chefName': chef!['name'],
    };
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => widget.selection['plan']['code'] == 'normal'
            ? SummaryScreen(selection: selection)
            : DetailsScreen(selection: selection),
      ),
    );
  }

  Widget card(Map item) {
    final selected = chef?['id'] == item['id'];

    return GestureDetector(
      onTap: () => setState(() => chef = item),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.fromLTRB(18, 0, 18, 14),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
              color: selected ? orangeColors.first : Colors.transparent, width: 2),
          boxShadow: const [
            BoxShadow(color: Color(0x14000000), blurRadius: 20, offset: Offset(0, 8)),
          ],
        ),
        child: Row(children: [
          const CircleAvatar(
            radius: 30,
            backgroundColor: Color(0xFFFFE3D3),
            child: Icon(Icons.soup_kitchen_rounded, color: Color(0xFFFF6B2C)),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('${item['name']}',
                  style: const TextStyle(
                      fontSize: 17, fontWeight: FontWeight.w800, color: ink)),
              Text('${item['cuisine']}', style: const TextStyle(color: Colors.black54)),
              Text('${item['areas']}',
                  style: const TextStyle(color: Colors.black45, fontSize: 12)),
            ]),
          ),
          if (selected) Icon(Icons.check_circle_rounded, color: orangeColors.first),
        ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => AnnotatedRegion(
        value: SystemUiOverlayStyle.light,
        child: Scaffold(
          backgroundColor: cream,
          body: ListView(padding: EdgeInsets.zero, children: [
            const OrangeHeader(
              title: '👨‍🍳 Choose your chef',
              subtitle: 'Your meals will be prepared by this chef.',
            ),
            const SizedBox(height: 18),
            ...ref.watch(chefsProvider).when(
                  loading: () => [const Center(child: CircularProgressIndicator())],
                  error: (_, __) => [
                    Center(
                      child: TextButton(
                        onPressed: () => ref.invalidate(chefsProvider),
                        child: const Text('Could not load. Tap to retry.'),
                      ),
                    ),
                  ],
                  data: (chefs) => [for (final item in chefs) card(item as Map)],
                ),
          ]),
          bottomNavigationBar: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: AbsorbPointer(
                absorbing: chef == null,
                child: Opacity(
                  opacity: chef == null ? 0.45 : 1,
                  child: GradientButton(
                    label: chef == null ? 'Select a chef to continue' : 'Continue',
                    colors: orangeColors,
                    onTap: next,
                  ),
                ),
              ),
            ),
          ),
        ),
      );
}