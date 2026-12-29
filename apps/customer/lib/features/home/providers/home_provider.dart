import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_shared/flutter_shared.dart';

final chefsProvider = FutureProvider<List<dynamic>>(
    (ref) async => (await api.get('/catalog/chefs')).data as List);

final specialsProvider = FutureProvider<List<dynamic>>(
    (ref) async => (await api.get('/catalog/specials')).data as List);