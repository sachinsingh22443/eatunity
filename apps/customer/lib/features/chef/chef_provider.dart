import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_shared/flutter_shared.dart';

final chefProvider = FutureProvider.autoDispose.family<Map<String, dynamic>, String>(
  (ref, id) async => (await api.get('/catalog/chefs/$id')).data as Map<String, dynamic>,
);