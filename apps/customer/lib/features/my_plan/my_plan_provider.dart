import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_shared/flutter_shared.dart';

final myPlanProvider = FutureProvider.autoDispose<Map<String, dynamic>>(
    (ref) async => (await api.get('/subscriptions/me')).data as Map<String, dynamic>);