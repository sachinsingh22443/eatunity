import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_shared/flutter_shared.dart';

final plansProvider = FutureProvider.autoDispose<List<dynamic>>(
    (ref) async => (await api.get('/plans')).data as List);