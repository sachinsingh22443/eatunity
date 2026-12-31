import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../address/address_screen.dart';

final selectedAddressProvider =
    NotifierProvider<SelectedAddress, String?>(SelectedAddress.new);

class SelectedAddress extends Notifier<String?> {
  @override
  String? build() {
    load();
    return null;
  }

  Future<void> load() async {
    final id = await SharedPreferencesAsync().getString('addressId');
    if (ref.mounted && id != null) state = id;
  }

  void select(String id) {
    state = id;
    SharedPreferencesAsync().setString('addressId', id);
  }
}

class HomeHeader extends ConsumerWidget {
  const HomeHeader({super.key});

  void openPicker(BuildContext context) {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      backgroundColor: const Color(0xFFFFF8F5),
      builder: (sheet) => Consumer(
        builder: (_, ref, __) {
          final addresses = ref.watch(addressesProvider);
          final selected = ref.watch(selectedAddressProvider);

          return SafeArea(
            child: ListView(shrinkWrap: true, padding: const EdgeInsets.all(16), children: [
              const Text('Choose delivery location',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
              const SizedBox(height: 8),
              ...addresses.when(
                loading: () => [const Center(child: CircularProgressIndicator())],
                error: (_, __) => [
                  TextButton(
                    onPressed: () => ref.invalidate(addressesProvider),
                    child: const Text('Could not load. Tap to retry.'),
                  ),
                ],
                data: (items) => [
                  for (final a in items)
                    ListTile(
                      leading: const Icon(Icons.location_on, color: Color(0xFFFF6B2C)),
                      title: Text('${a['label']}'),
                      subtitle: Text('${a['flat']}, ${a['area']}'),
                      trailing: selected == a['id']
                          ? const Icon(Icons.check_circle, color: Colors.green)
                          : null,
                      onTap: () {
                        ref.read(selectedAddressProvider.notifier).select('${a['id']}');
                        Navigator.pop(sheet);
                      },
                    ),
                ],
              ),
              const SizedBox(height: 8),
              FilledButton.icon(
                style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFFFF6B2C),
                    minimumSize: const Size.fromHeight(50)),
                icon: const Icon(Icons.my_location),
                label: const Text('Add new / Use current location'),
                onPressed: () async {
                  final container = ProviderScope.containerOf(context);
                  Navigator.pop(sheet);
                  await Navigator.push(context,
                      MaterialPageRoute(builder: (_) => const AddAddressScreen()));
                  container.invalidate(addressesProvider);
                },
              ),
            ]),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = ref.watch(addressesProvider).value ?? [];
    final selected = ref.watch(selectedAddressProvider);
    final address = items.where((a) => a['id'] == selected).firstOrNull ?? items.firstOrNull;

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Expanded(
          child: InkWell(
            onTap: () => openPicker(context),
            child: Row(children: [
              const Icon(Icons.location_on, color: Color(0xFF5B2A91)),
              const SizedBox(width: 8),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text('Deliver to ▾', style: TextStyle(fontSize: 12)),
                  Text(
                    address == null ? 'Select your location' : '${address['area']}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ]),
              ),
            ]),
          ),
        ),
        IconButton(onPressed: () {}, icon: const Icon(Icons.shopping_cart_outlined)),
        IconButton(onPressed: () {}, icon: const Icon(Icons.notifications_none)),
      ]),
      const SizedBox(height: 20),
      const Text('EatUnity',
          style: TextStyle(
              fontSize: 36, fontWeight: FontWeight.w800, color: Color(0xFF3B0A63))),
      const Text('Ghar ka Khana,\nSwad & Sehat Together ✨',
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
      const SizedBox(height: 18),
      const SearchBar(
          hintText: 'Search for dishes, chefs...', leading: Icon(Icons.search)),
    ]);
  }
}