import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_shared/flutter_shared.dart';
import '../home/providers/home_provider.dart';
import '../my_plan/day_view_screen.dart';
import 'chef_profile_screen.dart';

// backend/public/images/<name>.jpg ho to photo, warna icon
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
            gradient: LinearGradient(colors: [Color(0xFFFFD9C2), Color(0xFFEBD9F7)])),
        child: const Icon(Icons.soup_kitchen_rounded, size: 40, color: Color(0xFF5B2A91)),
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
          margin: const EdgeInsets.only(bottom: 16),
          clipBehavior: Clip.antiAlias,
          decoration: premiumCard(),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Photo(name: '${chef['name']}', height: 130),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Expanded(
                    child: Text('${chef['name']}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
                  ),
                  const Icon(Icons.verified_rounded, color: Color(0xFF12A866), size: 20),
                ]),
                Text('${chef['cuisine']}',
                    style: const TextStyle(color: orange, fontWeight: FontWeight.w700)),
                const SizedBox(height: 4),
                Text('Delivers to ${chef['areas']}',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Colors.black54, fontSize: 12)),
              ]),
            ),
          ]),
        ),
      );
}

class ChefsScreen extends ConsumerWidget {
  const ChefsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
        backgroundColor: const Color(0xFFFFF8F5),
        appBar: AppBar(title: const Text('Verified Chefs')),
        body: ref.watch(chefsProvider).when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (_, __) => Center(
                child: TextButton(
                  onPressed: () => ref.invalidate(chefsProvider),
                  child: const Text('Could not load. Tap to retry.'),
                ),
              ),
              data: (chefs) => ListView(
                padding: const EdgeInsets.all(16),
                children: [for (final chef in chefs) ChefCard(chef: chef as Map)],
              ),
            ),
      );
}