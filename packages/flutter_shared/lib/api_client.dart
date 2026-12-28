import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

const _storage = FlutterSecureStorage();
const _options = {'baseUrl': 'http://localhost:4000'};

Dio _newDio() => Dio(BaseOptions(
      baseUrl: _options['baseUrl']!,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 15),
    ));

Future<void> saveTokens(String access, String refresh) async {
  await _storage.write(key: 'accessToken', value: access);
  await _storage.write(key: 'refreshToken', value: refresh);
}

Future<String?> readRefreshToken() => _storage.read(key: 'refreshToken');
Future<void> clearTokens() => _storage.deleteAll();

final api = _newDio()
  ..interceptors.add(QueuedInterceptorsWrapper(
    onRequest: (request, handler) async {
      final token = await _storage.read(key: 'accessToken');
      if (token != null) request.headers['Authorization'] = 'Bearer $token';
      handler.next(request);
    },
    onError: (error, handler) async {
      final request = error.requestOptions;
      final isAuthCall = request.path.startsWith('/auth/') && request.path != '/auth/me';
      if (error.response?.statusCode != 401 || isAuthCall) return handler.next(error);

      try {
        var access = await _storage.read(key: 'accessToken');
        // Kisi aur request ne pehle hi refresh kar diya ho to dobara nahi
        if (request.headers['Authorization'] == 'Bearer $access') {
          final res = await _newDio()
              .post('/auth/refresh', data: {'refreshToken': await readRefreshToken()});
          access = res.data['accessToken'] as String;
          await saveTokens(access, res.data['refreshToken'] as String);
        }
        request.headers['Authorization'] = 'Bearer $access';
        handler.resolve(await _newDio().fetch(request));
      } on DioException catch (e) {
        if (e.response?.statusCode == 401) await clearTokens();
        handler.next(e);
      }
    },
  ));