import 'dart:async';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_shared/flutter_shared.dart';
import 'package:geolocator/geolocator.dart';

final addressesProvider =
    FutureProvider.autoDispose<List>((ref) async => (await api.get('/addresses')).data as List);

String errorText(Object e) {
  final body = e is DioException ? e.response?.data : null;
  return body is Map ? '${body['message']}' : 'Something went wrong.';
}

class AddressScreen extends ConsumerWidget {
  const AddressScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
        backgroundColor: const Color(0xFFFFF8F5),
        appBar: AppBar(title: const Text('My Addresses')),
        floatingActionButton: FloatingActionButton.extended(
          backgroundColor: const Color(0xFFFF6B2C),
          foregroundColor: Colors.white,
          icon: const Icon(Icons.add),
          label: const Text('Add address'),
          onPressed: () async {
            await Navigator.push(
                context, MaterialPageRoute(builder: (_) => const AddAddressScreen()));
            ref.invalidate(addressesProvider);
          },
        ),
        body: ref.watch(addressesProvider).when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (_, __) => Center(
                child: TextButton(
                  onPressed: () => ref.invalidate(addressesProvider),
                  child: const Text('Could not load. Tap to retry.'),
                ),
              ),
              data: (items) => items.isEmpty
                  ? const Center(child: Text('No saved address yet.'))
                  : ListView(padding: const EdgeInsets.all(16), children: [
                      for (final a in items)
                        Card(
                          color: Colors.white,
                          child: ListTile(
                            leading: const Icon(Icons.location_on, color: Color(0xFFFF6B2C)),
                            title: Text('${a['label']}'),
                            subtitle: Text('${a['flat']}, ${a['area']} - ${a['pincode']}'),
                            trailing: IconButton(
                              icon: const Icon(Icons.delete_outline),
                              onPressed: () async {
                                try {
                                  await api.delete('/addresses/${a['id']}');
                                  ref.invalidate(addressesProvider);
                                } on DioException catch (e) {
                                  if (!context.mounted) return;
                                  ScaffoldMessenger.of(context)
                                      .showSnackBar(SnackBar(content: Text(errorText(e))));
                                }
                              },
                            ),
                          ),
                        ),
                    ]),
            ),
      );
}

class AddAddressScreen extends StatefulWidget {
  const AddAddressScreen({super.key});

  @override
  State<AddAddressScreen> createState() => _AddAddressScreenState();
}

class _AddAddressScreenState extends State<AddAddressScreen> {
  final area = TextEditingController();
  final flat = TextEditingController();
  final landmark = TextEditingController();
  final pincode = TextEditingController();
  List suggestions = [];
  Timer? timer;
  double? lat, lng;
  String label = 'Home';
  bool busy = false;

  @override
  void dispose() {
    timer?.cancel();
    for (final c in [area, flat, landmark, pincode]) {
      c.dispose();
    }
    super.dispose();
  }

  void show(String text) {
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  // Typing rukne ke baad hi search, taaki Google ka bill kam rahe
  void search(String text) {
    lat = lng = null;
    timer?.cancel();
    timer = Timer(const Duration(milliseconds: 400), () async {
      try {
        final res = await api.get('/addresses/search', queryParameters: {'q': text});
        if (mounted && area.text == text) setState(() => suggestions = res.data as List);
      } on DioException catch (e) {
        show(errorText(e));
      }
    });
  }

  Future<void> current() async {
    setState(() => busy = true);
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        return show('Turn on GPS, or type your address.');
      }
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return show('Location permission denied. Type your address.');
      }
      final position = await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(timeLimit: Duration(seconds: 15)));
      final res = await api.get('/addresses/reverse',
          queryParameters: {'lat': position.latitude, 'lng': position.longitude});
      if (!mounted) return;
      timer?.cancel();
      lat = position.latitude;
      lng = position.longitude;
      area.text = '${res.data['area']}';
      pincode.text = '${res.data['pincode']}';
      suggestions = [];
    } catch (e) {
      show(errorText(e));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> save() async {
    setState(() => busy = true);
    try {
      await api.post('/addresses', data: {
        'label': label,
        'area': area.text.trim(),
        'flat': flat.text.trim(),
        'landmark': landmark.text.trim(),
        'pincode': pincode.text.trim(),
        if (lat != null) 'lat': lat,
        if (lng != null) 'lng': lng,
      });
      if (mounted) Navigator.pop(context);
    } on DioException catch (e) {
      show(errorText(e));
      if (mounted) setState(() => busy = false);
    }
  }

  Widget field(String name, TextEditingController c,
          {void Function(String)? onChanged, TextInputType? type}) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: TextField(
          controller: c,
          onChanged: onChanged,
          keyboardType: type,
          decoration: InputDecoration(
            labelText: name,
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(18)),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: const Color(0xFFFFF8F5),
        appBar: AppBar(title: const Text('Add address')),
        body: ListView(padding: const EdgeInsets.all(18), children: [
          OutlinedButton.icon(
            icon: const Icon(Icons.my_location),
            label: const Text('Use current location'),
            onPressed: busy ? null : current,
          ),
          const SizedBox(height: 16),
          field('Search area, colony or society', area, onChanged: search),
          for (final s in suggestions.take(5))
            ListTile(
              dense: true,
              leading: const Icon(Icons.location_on_outlined),
              title: Text('$s'),
              onTap: () => setState(() {
                area.text = '$s';
                suggestions = [];
              }),
            ),
          field('Flat / House number', flat),
          field('Landmark (optional)', landmark),
          field('Pincode', pincode, type: TextInputType.number),
          Wrap(spacing: 8, children: [
            for (final option in ['Home', 'Office', 'Other'])
              ChoiceChip(
                label: Text(option),
                selected: label == option,
                onSelected: (_) => setState(() => label = option),
              ),
          ]),
          const SizedBox(height: 18),
          FilledButton(
            style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFFFF6B2C),
                minimumSize: const Size.fromHeight(52)),
            onPressed: busy ? null : save,
            child: Text(busy ? 'Please wait...' : 'Save address'),
          ),
        ]),
      );
}