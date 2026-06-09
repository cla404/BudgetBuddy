import 'package:dio/dio.dart';

import '../config/api_config.dart';

typedef TokenGetter = Future<String?> Function();
typedef TokenSetter = Future<void> Function(String token);
typedef TokenClearer = Future<void> Function();

class ApiClient {
  ApiClient({
    required this.getToken,
    required this.setToken,
    required this.clearToken,
  }) {
    _dio = Dio(
      BaseOptions(
        baseUrl: ApiConfig.baseUrl,
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 10),
        headers: {'Content-Type': 'application/json'},
      ),
    );

    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await getToken();
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
      ),
    );
  }

  final TokenGetter getToken;
  final TokenSetter setToken;
  final TokenClearer clearToken;

  late final Dio _dio;
  Dio get dio => _dio;
}
