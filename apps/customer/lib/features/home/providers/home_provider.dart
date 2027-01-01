import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_shared/flutter_shared.dart';
import '../../address/address_screen.dart';
import '../widgets/home_header.dart';

Future<List<dynamic>> _nearby(Ref ref, String path) async {
  final selected = ref.watch(selectedAddressProvider);
  final items = await ref.watch(addressesProvider.future);
  final address = items.where((a) => a['id'] == selected).firstOrNull ?? items.firstOrNull;
  if (address == null || address['lat'] == null) return [];

  final res = await api.get(path, queryParameters: {'lat': address['lat'], 'lng': address['lng']});
  return res.data as List;
}

final chefsProvider = FutureProvider.autoDispose<List<dynamic>>(
    (ref) => _nearby(ref, '/catalog/chefs'));

final specialsProvider = FutureProvider.autoDispose<List<dynamic>>(
    (ref) => _nearby(ref, '/catalog/specials'));