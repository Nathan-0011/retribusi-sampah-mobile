import 'package:dio/dio.dart';
import 'package:core_auth/core_auth.dart';
import 'package:core_network/core_network.dart';

/// AppAuthRepository untuk app_retribusi
/// Mendeskripsikan logika autentikasi yang spesifik untuk app masyarakat
class AppAuthRepository {
  final Dio _dio;
  final TokenStorage _storage;

  AppAuthRepository(this._dio, this._storage);

  /// Login mobile masyarakat.
  ///
  /// Endpoint yang benar untuk mobile:
  /// POST /auth/api/v1/mobile/login
  ///
  /// Body wajib:
  /// - username
  /// - password
  /// - tenant_id
  /// - app_code
  Future<AuthToken> login(String username, String password) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/auth/api/v1/mobile/login',
      data: {
        'username': username.trim(),
        'password': password,
        'tenant_id': AppConfig.tenantId,
        'app_code': AppConfig.appCode,
      },
      options: Options(
        contentType: Headers.jsonContentType,
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'X-Tenant-Id': AppConfig.tenantId,
        },
      ),
    );

    final root = response.data ?? <String, dynamic>{};
    final data = root['data'] is Map<String, dynamic>
        ? root['data'] as Map<String, dynamic>
        : root;

    final token = AuthToken.fromJson(data);
    await _storage.save(token);

    return token;
  }

  Future<AuthToken?> getToken() {
    return _storage.read();
  }

  Future<void> logout() async {
    await _storage.delete();
  }

  Future<bool> isLoggedIn() async {
    final token = await _storage.read();
    return token != null && !token.isExpired;
  }
}