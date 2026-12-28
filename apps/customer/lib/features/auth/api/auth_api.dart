import 'package:flutter_shared/flutter_shared.dart';

class AuthApi {
  Future<Map<String, dynamic>> login(String target, String password) async {
    final res = await api.post('/auth/login', data: {'target': target, 'password': password});
    return res.data as Map<String, dynamic>;
  }

  Future<void> register(String target, String password) =>
      api.post('/auth/register', data: {'target': target, 'password': password});

  Future<void> verifyOtp(String target, String code) =>
      api.post('/auth/verify-otp', data: {'target': target, 'code': code});

  Future<void> forgotPassword(String target) =>
      api.post('/auth/forgot-password', data: {'target': target});

  Future<void> resetPassword(String target, String code, String password) => api.post(
        '/auth/reset-password',
        data: {'target': target, 'code': code, 'password': password},
      );
}