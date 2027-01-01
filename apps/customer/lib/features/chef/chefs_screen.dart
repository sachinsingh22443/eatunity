import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_shared/flutter_shared.dart';
import '../home/providers/home_provider.dart';
import '../my_plan/day_view_screen.dart';
import '../plans/plan_ui.dart';
import 'chef_profile_screen.dart';

class Photo extends StatelessWidget {
  const Photo({super.key, required this.name, required this.height, this.width});
  final String name;
  final double height;
  final double? width;

  @override
  Widget build(BuildContext context) {
    final file = name.toLowerCase().replaceAll(RegExp('[^a-z0-9]+'), '-');
    return Image.network(
      '${api.options.baseUrl}/images/$file.jpg',
      height: height,
      width: width ?? double.infinity,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => Container(
        height: height,
        width: width ?? double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF5B25A8), Color(0xFFFF8A5C)],
          ),
        ),
        child: const Icon(Icons.soup_kitchen_rounded, size: 40, color: Colors.white70),
      ),
    );
  }
}

class ChefCard extends StatelessWidget {
  const ChefCard({super.key, required this.chef});
  final Map chef;

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => ChefProfileScreen(chefId: '${chef['id']}')),
        ),
        child: Container(
          margin: const EdgeInsets.only(bottom: 18),
          clipBehavior: Clip.antiAlias,
          decoration: premiumCard(),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Stack(children: [
              Photo(name: '${chef['name']}', height: 140),
              Positioned(
                top: 12,
                right: 12,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: const Color(0xFF12A866),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Row(mainAxisSize: MainAxisSize.min, children: [
                    Icon(Icons.verified_rounded, size: 14, color: Colors.white),
                    SizedBox(width: 4),
                    Text('Verified',
                        style: TextStyle(
                            color: Colors.white, fontSize: 11, fontWeight: FontWeight.w800)),
                  ]),
                ),
              ),
            ]),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('${chef['name']}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.w800, color: ink)),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF1E8FA),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text('${chef['cuisine']}',
                      style: const TextStyle(
                          color: Color(0xFF5B25A8),
                          fontSize: 12,
                          fontWeight: FontWeight.w700)),
                ),
                const SizedBox(height: 8),
                Row(children: [
                  const Icon(Icons.location_on_rounded, size: 14, color: orange),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text('${chef['areas']}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: Colors.black54, fontSize: 12)),
                  ),
                ]),
              ]),
            ),
          ]),
        ),
      );
}

class ChefsScreen extends ConsumerStatefulWidget {
  const ChefsScreen({super.key});

  @override
  ConsumerState<ChefsScreen> createState() => _ChefsScreenState();
}

class _ChefsScreenState extends ConsumerState<ChefsScreen> {
  String query = '';
  String cuisine = 'All';

  List<Widget> results(List<dynamic> data) {
    final chefs = data.cast<Map>();
    final cuisines = {'All', for (final c in chefs) '${c['cuisine']}'};
    final list = chefs.where((c) =>
        (cuisine == 'All' || c['cuisine'] == cuisine) &&
        '${c['name']} ${c['cuisine']}'.toLowerCase().contains(query.toLowerCase()));

    return [
      SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(children: [
          for (final option in cuisines)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                label: Text(option),
                shape: const StadiumBorder(),
                selected: cuisine == option,
                selectedColor: const Color(0xFFFFE3D3),
                onSelected: (_) => setState(() => cuisine = option),
              ),
            ),
        ]),
      ),
      const SizedBox(height: 16),
      if (list.isEmpty) const Center(child: Text('No chefs found near you.')),
      for (final chef in list) ChefCard(chef: chef),
    ];
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: cream,
        body: ListView(padding: EdgeInsets.zero, children: [
          const PurpleHeader(
              title: 'Verified Chefs', subtitle: 'Home chefs within 10 km of you'),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              TextField(
                onChanged: (value) => setState(() => query = value),
                decoration: InputDecoration(
                  hintText: 'Search chef or cuisine',
                  prefixIcon: const Icon(Icons.search_rounded),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(20), borderSide: BorderSide.none),
                ),
              ),
              const SizedBox(height: 12),
              ...ref.watch(chefsProvider).when(
                    loading: () => [const Center(child: CircularProgressIndicator())],
                    error: (_, __) => [
                      TextButton(
                        onPressed: () => ref.invalidate(chefsProvider),
                        child: const Text('Could not load. Tap to retry.'),
                      ),
                    ],
                    data: results,
                  ),
            ]),
          ),
        ]),
      );
}