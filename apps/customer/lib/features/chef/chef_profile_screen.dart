import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'chef_provider.dart';

class ChefProfileScreen extends ConsumerWidget {
  const ChefProfileScreen({super.key, required this.chefId});
  final String chefId;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
        backgroundColor: const Color(0xFFFFF8F5),
        appBar: AppBar(title: const Text('Chef')),
        body: ref.watch(chefProvider(chefId)).when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (_, _) => Center(
                child: TextButton(
                  onPressed: () => ref.invalidate(chefProvider(chefId)),
                  child: const Text('Could not load. Tap to retry.'),
                ),
              ),
              data: (chef) => ListView(padding: const EdgeInsets.all(16), children: [
                Text('${chef['name']}',
                    style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800)),
                Text('${chef['cuisine']}'),
                const SizedBox(height: 8),
                Text('Delivers to ${chef['areas']}'),
                const SizedBox(height: 20),
                const Text('All dishes',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
                for (final dish in chef['dishes'] as List)
                  Card(
                    color: Colors.white,
                    child: ListTile(
                      leading: Icon(Icons.circle,
                          size: 14, color: dish['isVeg'] ? Colors.green : Colors.red),
                      title: Text('${dish['name']}'),
                      trailing: Text('₹${dish['price']}',
                          style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFFFF6B2C))),
                    ),
                  ),
              ]),
            ),
      );
}