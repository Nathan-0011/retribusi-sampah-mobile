import 'dart:math';

import 'package:core_auth/core_auth.dart';
import 'package:core_network/core_network.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

// ─── Exception ────────────────────────────────────────────────────────────────

class AuthRepositoryException implements Exception {
  AuthRepositoryException({
    required this.message,
    required this.statusCode,
    this.originalException,
  });

  final String message;
  final int? statusCode;
  final Exception? originalException;

  @override
  String toString() => message;
}

// ─── Result ──────────────────────────────────────────────────────────────────

class MobileLoginResult {
  const MobileLoginResult({
    required this.accessToken,
    required this.refreshToken,
    required this.userId,
    required this.displayName,
    required this.username,
  });

  final String accessToken;
  final String refreshToken;
  final String userId;
  final String displayName;
  final String username;
}

// ─── Repository ───────────────────────────────────────────────────────────────

class MobileAuthRepository {
  MobileAuthRepository({required TokenStorage tokenStorage})
      : _tokenStorage = tokenStorage,
        _dio = Dio(
          BaseOptions(
            baseUrl: AppConfig.finalMobileAuthBaseUrl,
            connectTimeout: Duration(milliseconds: AppConfig.timeoutMs),
            receiveTimeout: Duration(milliseconds: AppConfig.timeoutMs),
            headers: {
              'Accept': 'application/json',
              'Content-Type': 'application/json',
            },
            validateStatus: (status) => status != null && status < 500,
          ),
        );

  final TokenStorage _tokenStorage;
  final Dio _dio;
  String? _deviceId;

  Future<MobileLoginResult> login({
    required String username,
    required String password,
  }) async {
    try {
      final deviceId = await _resolveDeviceId();
      final platform = kIsWeb ? 'web' : 'android';
      final loginResponse = await _performStep1Login(
        username,
        password,
        deviceId: deviceId,
        platform: platform,
      );
      // ── Extract user_type dari choices yang tersedia ──
      final userType = _extractUserType(loginResponse);
      if (userType == null) {
        throw AuthRepositoryException(
          message: 'Tipe pengguna tidak ditemukan. Hubungi administrator.',
          statusCode: null,
        );
      }

      // ── STEP 2: Issue token dengan session_id + tenant + app_code + user_type ──
      final tokenResponse = await _performStep2Issue(
        loginSessionId: loginResponse['login_session_id'] as String,
        userType: userType,
      );

      // ── Parse token response ──
      return _parseLoginResponse(tokenResponse, username);
    } on AuthRepositoryException {
      rethrow;
    } on DioException catch (e) {
      print('🔴 DEBUG: DioException caught in login: $e');
      throw _handleDioException(e);
    } catch (e) {
      print('🔴 DEBUG: Generic exception caught in login: $e');
      throw AuthRepositoryException(
        message: 'Terjadi kesalahan: ${e.toString()}',
        statusCode: null,
        originalException: e is Exception ? e : null,
      );
    }
  }

  /// Extract user_type dari Step 1 response choices
  String? _extractUserType(Map<String, dynamic> step1Data) {
    try {
      // Try extract dari choices.user_types
      final choices = step1Data['choices'] as Map<String, dynamic>?;
      if (choices != null) {
        final userTypes = choices['user_types'] as List<dynamic>?;
        if (userTypes != null && userTypes.isNotEmpty) {
          // Ambil user_type yang pertama dari list
          final firstUserType = userTypes.first as Map<String, dynamic>?;
          final userType = firstUserType?['user_type'] as String?;
          if (userType != null && userType.isNotEmpty) {
            return userType;
          }
        }
      }

      // Fallback: cek langsung dari response root
      final userType = step1Data['user_type'] as String?;
      if (userType != null && userType.isNotEmpty) {
        return userType;
      }

      // Jika masih tidak ada, gunakan 'petugas' sebagai fallback
      return 'petugas';
    } catch (_) {
      return 'petugas'; // Fallback
    }
  }

  /// STEP 1: POST /auth/api/v1/login - Get login session ID
  Future<Map<String, dynamic>> _performStep1Login(
    String username,
    String password, {
    required String deviceId,
    required String platform,
  }) async {
    final baseUrl = _dio.options.baseUrl;
    final fullUrl = '$baseUrl/auth/api/v1/login';
    print('🔐 DEBUG: Attempting login to: $fullUrl');
    print('🔐 DEBUG: Base URL from Dio: $baseUrl');

    final response = await _dio.post<Map<String, dynamic>>(
      '/auth/api/v1/login',
      data: {
        'username': username,
        'password': password,
        'device_id': deviceId,
        'platform': platform,
      },
    );

    if (response.statusCode == null || response.statusCode! >= 400) {
      return _handleErrorResponse(response);
    }

    final responseData = response.data;
    if (responseData is! Map<String, dynamic>) {
      throw AuthRepositoryException(
        message: 'Format respons login tidak valid',
        statusCode: response.statusCode,
      );
    }

    final data = responseData['data'] as Map<String, dynamic>?;
    if (data == null) {
      throw AuthRepositoryException(
        message: 'Data respons login kosong',
        statusCode: response.statusCode,
      );
    }

    final sessionId = data['login_session_id'] as String?;
    if (sessionId == null) {
      throw AuthRepositoryException(
        message: 'Session ID tidak diterima dari server',
        statusCode: response.statusCode,
      );
    }

    return data;
  }

  /// STEP 2: POST /auth/api/v1/issue - Get access token
  Future<Response<Map<String, dynamic>>> _performStep2Issue({
    required String loginSessionId,
    required String userType,
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/auth/api/v1/issue',
      data: {
        'login_session_id': loginSessionId,
        'tenant_id': AppConfig.tenantId,
        'app_code': AppConfig.appCode,
        'user_type': userType,
      },
    );

    if (response.statusCode == null || response.statusCode! >= 400) {
      return _handleErrorResponse(response);
    }

    return response;
  }

  Future<void> logout() => _tokenStorage.delete();

  Future<AuthToken?> getStoredToken() => _tokenStorage.read();

  // ── Private Helpers ───────────────────────────────────────────────────────

  /// Parse successful login response dari Step 2 (/auth/api/v1/issue)
  Future<MobileLoginResult> _parseLoginResponse(
    Response<dynamic> response,
    String username,
  ) async {
    try {
      final responseData = response.data;

      // Validasi struktur response
      if (responseData is! Map<String, dynamic>) {
        throw AuthRepositoryException(
          message: 'Format respons tidak valid',
          statusCode: response.statusCode,
        );
      }

      final data = responseData['data'] as Map<String, dynamic>?;
      if (data == null) {
        throw AuthRepositoryException(
          message: 'Data respons kosong',
          statusCode: response.statusCode,
        );
      }

      // Ekstrak token - bisa ada di data langsung atau nested
      var accessToken = data['access_token'] as String?;
      if (accessToken == null) {
        // Coba cari di nested token field
        final token = data['token'] as Map<String, dynamic>?;
        if (token != null) {
          accessToken = token['access_token'] as String?;
        }
      }

      if (accessToken == null) {
        throw AuthRepositoryException(
          message: 'Token akses tidak diterima dari server',
          statusCode: response.statusCode,
        );
      }

      final refreshToken = data['refresh_token'] as String? ?? '';

      // Untuk Step 2 response, user info mungkin tidak ada
      // Gunakan dari Step 1 atau dari JWT decode
      final displayName = data['display_name'] as String? ?? username;

      // Simpan token
      final token = AuthToken(
        accessToken: accessToken,
        refreshToken: refreshToken,
      );
      await _tokenStorage.save(token);

      return MobileLoginResult(
        accessToken: token.accessToken,
        refreshToken: token.refreshToken,
        userId: '', // Will be decoded from JWT later if needed
        displayName: displayName,
        username: username,
      );
    } catch (e) {
      if (e is AuthRepositoryException) rethrow;
      throw AuthRepositoryException(
        message: 'Gagal memproses respons login: ${e.toString()}',
        statusCode: response.statusCode,
        originalException: e is Exception ? e : null,
      );
    }
  }

  Never _handleErrorResponse(Response<dynamic> response) {
    final data = response.data;
    final message =
        data is Map<String, dynamic> ? data['message'] ?? data['error'] : null;
    throw AuthRepositoryException(
      message: message?.toString() ?? 'Login gagal. Periksa kredensial Anda.',
      statusCode: response.statusCode,
    );
  }

  AuthRepositoryException _handleDioException(DioException exception) {
    final response = exception.response;
    final data = response?.data;
    final message =
        data is Map<String, dynamic> ? data['message'] ?? data['error'] : null;
    return AuthRepositoryException(
      message: message?.toString() ??
          (exception.type == DioExceptionType.connectionTimeout ||
                  exception.type == DioExceptionType.receiveTimeout
              ? 'Koneksi timeout. Coba lagi.'
              : 'Tidak dapat terhubung ke server. Periksa koneksi internet Anda.'),
      statusCode: response?.statusCode,
      originalException: exception,
    );
  }

  Future<String> _resolveDeviceId() async => _deviceId ??= _generateDeviceId();

  String _generateDeviceId() {
    const chars = 'abcdefghijklmnopqrstuvwxyz0123456789';
    final rng = Random.secure();
    final prefix = kIsWeb ? 'WEB' : 'ANDROID';
    final suffix =
        List.generate(16, (_) => chars[rng.nextInt(chars.length)]).join();
    return '$prefix-$suffix';
  }
}
