import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_shared/flutter_shared.dart';
import '../api/auth_api.dart';

final authProvider = NotifierProvider<AuthNotifier, bool>(AuthNotifier.new);

class AuthNotifier extends Notifier<bool> {
  @override
  bool build() => false; // loading

  // Success par null, warna error message
  Future<String?> _run(Future<void> Function() action) async {
    state = true;
    try {
      await action();
      return null;
    } on DioException catch (e) {
      final body = e.response?.data;
      return body is Map ? body['message'] as String? : 'Cannot reach server.';
    } finally {
      state = false;
    }
  }

  Future<String?> login(String target, String password) => _run(() async {
        final data = await AuthApi().login(target, password);
        await saveTokens(data['accessToken'] as String, data['refreshToken'] as String);
      });

  Future<String?> register(String target, String password) =>
      _run(() => AuthApi().register(target, password));

  Future<String?> verifyOtp(String target, String code) =>
      _run(() => AuthApi().verifyOtp(target, code));

  Future<String?> forgotPassword(String target) =>
      _run(() => AuthApi().forgotPassword(target));

  Future<String?> resetPassword(String target, String code, String password) =>
      _run(() => AuthApi().resetPassword(target, code, password));

  Future<void> logout() async {
    try {
      await api.post('/auth/logout', data: {'refreshToken': await readRefreshToken()});
    } on DioException {
      // Server na mile tab bhi phone se logout
    }
    await clearTokens();
  }
}