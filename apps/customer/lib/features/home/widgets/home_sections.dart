import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../chef/chef_profile_screen.dart';
import '../providers/home_provider.dart';

class HomeSections extends ConsumerWidget {
  const HomeSections({super.key});

  Widget section(String title, AsyncValue<List<dynamic>> data,
          List<Widget> Function(Map item) lines) =>
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Padding(
          padding: const EdgeInsets.only(top: 24, bottom: 12),
          child: Text(title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
        ),
        data.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, _) => const Text('Could not load. Pull down to retry.'),
          data: (items) => items.isEmpty
              ? const Text('Nothing available right now.')
              : SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(children: [
                    for (final item in items)
                      SizedBox(
                        width: 210,
                        child: Card(
                          color: Colors.white,
                          child: Padding(
                            padding: const EdgeInsets.all(14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: lines(item as Map),
                            ),
                          ),
                        ),
                      ),
                  ]),
                ),
        ),
      ]);

  Widget bold(String text) => Text(text,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: const TextStyle(fontWeight: FontWeight.w700));

  Widget line(String text) => Text(text, maxLines: 1, overflow: TextOverflow.ellipsis);

  @override
  Widget build(BuildContext context, WidgetRef ref) => Column(children: [
        section('Verified Chefs', ref.watch(chefsProvider), (chef) => [
              const Icon(Icons.verified, color: Colors.green),
              bold('${chef['name']}'),
              line('${chef['cuisine']}'),
              line('${chef['areas']}'),
              TextButton(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => ChefProfileScreen(chefId: '${chef['id']}')),
                ),
                child: const Text('View profile →'),
              ),
            ]),
        section('Tomorrow Specials', ref.watch(specialsProvider), (dish) => [
              bold('${dish['name']}'),
              line('by ${dish['chef']}'),
              line('₹${dish['price']} · ${dish['left']} left'),
              const SizedBox(height: 8),
              FilledButton(
                style: FilledButton.styleFrom(backgroundColor: const Color(0xFFFF6B2C)),
                onPressed: dish['left'] > 0
                    ? () => ScaffoldMessenger.of(context)
                        .showSnackBar(const SnackBar(content: Text('Cart is coming soon')))
                    : null,
                child: Text(dish['left'] > 0 ? '+ Add' : 'Sold Out'),
              ),
            ]),
      ]);
}