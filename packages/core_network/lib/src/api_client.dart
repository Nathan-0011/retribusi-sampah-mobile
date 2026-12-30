import 'package:dio/dio.dart';
import 'package:core_auth/core_auth.dart';

import 'app_config.dart';
import 'interceptors/correlation_interceptor.dart';

/// Singleton Dio client — semua service gunakan instance ini.
///
/// Fix:
/// - Jika Dio singleton sudah pernah dibuat tanpa TokenStorage,
///   AuthInterceptor tetap bisa ditambahkan belakangan.
/// - AuthInterceptor dipasang sebelum LogInterceptor supaya header Authorization
///   ikut terlihat di log request.
class ApiClient {
  ApiClient._();

  static Dio? _instance;

  static Dio instance({TokenStorage? tokenStorage}) {
    _instance ??= _build(null);

    if (tokenStorage != null) {
      _ensureAuthInterceptor(_instance!, tokenStorage);
    }

    return _instance!;
  }

  static Dio create({TokenStorage? tokenStorage}) {
    final dio = _build(null);

    if (tokenStorage != null) {
      _ensureAuthInterceptor(dio, tokenStorage);
    }

    return dio;
  }

  static Dio _build(TokenStorage? tokenStorage) {
    final dio = Dio(
      BaseOptions(
        baseUrl: AppConfig.finalBaseUrl,
        connectTimeout: Duration(milliseconds: AppConfig.timeoutMs),
        sendTimeout: Duration(milliseconds: AppConfig.timeoutMs),
        receiveTimeout: Duration(milliseconds: AppConfig.timeoutMs),
        receiveDataWhenStatusError: true,
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'X-Tenant-Id': AppConfig.tenantId,
        },
      ),
    );

    dio.interceptors.add(CorrelationInterceptor());

    if (tokenStorage != null) {
      _ensureAuthInterceptor(dio, tokenStorage);
    }

    if (AppConfig.isLocal) {
      dio.interceptors.add(
        LogInterceptor(
          request: true,
          requestHeader: true,
          requestBody: true,
          responseHeader: true,
          responseBody: true,
          error: true,
        ),
      );
    }

    return dio;
  }

  static void _ensureAuthInterceptor(Dio dio, TokenStorage tokenStorage) {
    final alreadyExists = dio.interceptors.any(
      (interceptor) => interceptor is AuthInterceptor,
    );

    if (alreadyExists) return;

    final authInterceptor = AuthInterceptor(tokenStorage: tokenStorage, dio: dio);

    final logIndex = dio.interceptors.indexWhere(
      (interceptor) => interceptor is LogInterceptor,
    );

    if (logIndex >= 0) {
      dio.interceptors.insert(logIndex, authInterceptor);
    } else {
      dio.interceptors.add(authInterceptor);
    }
  }

  /// Reset instance — berguna saat unit test / debug.
  static void reset() {
    _instance = null;
  }
}