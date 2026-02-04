import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'config.dart';

Dio makeDio() {
  final dio = Dio(
    BaseOptions(
      baseUrl: AppConfig.I.baseUrl,
      connectTimeout: const Duration(seconds: 20),
      receiveTimeout: const Duration(seconds: 30),
      sendTimeout: const Duration(seconds: 30),
      headers: {'Content-Type': 'application/json'},
    ),
  );

  // 🔄 Update baseUrl dynamically
  AppConfig.I.addListener(() {
    dio.options.baseUrl = AppConfig.I.baseUrl;
  });

  dio.interceptors.add(
    InterceptorsWrapper(
      /// Attach token
      onRequest: (options, handler) async {
        const storage = FlutterSecureStorage();
        final token = await storage.read(key: 'jwt_token');
        if (token != null && token.isNotEmpty) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        handler.next(options);
      },

      /// Handle session expiry
      onError: (DioException e, handler) async {
        if (e.response?.statusCode == 401) {
          const storage = FlutterSecureStorage();
          await storage.delete(key: 'jwt_token');
          await storage.delete(key: 'username');
        }
        handler.next(e);
      },
    ),
  );

  return dio;
}