import 'package:dio/dio.dart';
import 'models/auth_token.dart';
import 'models/login_request.dart';
import 'token_storage.dart';

class AuthRepository {
  const AuthRepository({
    required Dio dio,
    required TokenStorage tokenStorage,
  })  : _dio = dio,
        _tokenStorage = tokenStorage;

  final Dio _dio;
  final TokenStorage _tokenStorage;

  /// Login 2-step:
  /// 1. POST /auth/api/v1/login → login_session_id + choices
  /// 2. POST /auth/api/v1/issue → access_token
  Future<AuthToken> login(LoginRequest request) async {
    final formOptions = Options(
      contentType: Headers.formUrlEncodedContentType,
    );

    // Step 1: credentials
    final step1 = await _dio.post(
      '/auth/api/v1/login',
      data: request.toJson(),
      options: formOptions,
    );
    final step1Data = step1.data['data'] as Map<String, dynamic>;
    final sessionId = step1Data['login_session_id'] as String;
    final userMap = step1Data['user'] as Map<String, dynamic>? ?? {};
    final displayName = userMap['display_name'] as String? ??
        userMap['username'] as String? ??
        '';

    // Pick tenant and user_type (prefer requested values if available)
    final choices = step1Data['choices'] as Map<String, dynamic>;
    final tenants = choices['tenants'] as List<dynamic>;
    final tenantId = request.preferredTenantId != null
        ? tenants.cast<Map<String, dynamic>>().firstWhere(
              (t) => t['tenant_id'] == request.preferredTenantId,
              orElse: () => tenants.first as Map<String, dynamic>,
            )['tenant_id'] as String
        : (tenants.first as Map<String, dynamic>)['tenant_id'] as String;

    // Pick app_code: prefer request.appCode if allowed for this tenant,
    // otherwise fall back to the first allowed app returned by backend.
    // This avoids 403 APP_NOT_ALLOWED when the client-side app_code config
    // doesn't match the server-side auth configuration.
    String appCode = request.appCode;
    final appsByTenantRaw = choices['apps_by_tenant'];
    if (appsByTenantRaw is Map<String, dynamic>) {
      final appsRaw = appsByTenantRaw[tenantId];
      if (appsRaw is List && appsRaw.isNotEmpty) {
        final apps = appsRaw.cast<Map<String, dynamic>>();
        final requestedAllowed = apps.any(
          (a) => (a['app_code'] as String?) == request.appCode,
        );
        appCode = requestedAllowed
            ? request.appCode
            : (apps.first['app_code'] as String?) ?? request.appCode;
      }
    }

    final userTypes = choices['user_types'] as List<dynamic>;
    final userType = request.preferredUserType != null
        ? userTypes.cast<Map<String, dynamic>>().firstWhere(
              (u) => u['user_type'] == request.preferredUserType,
              orElse: () => userTypes.first as Map<String, dynamic>,
            )['user_type'] as String
        : (userTypes.first as Map<String, dynamic>)['user_type'] as String;

    // Step 2: issue token
    final step2 = await _dio.post(
      '/auth/api/v1/issue',
      data: {
        'login_session_id': sessionId,
        'tenant_id': tenantId,
        'app_code': appCode,
        'user_type': userType,
      },
      options: formOptions,
    );
    final token = AuthToken.fromJson(
      step2.data['data'] as Map<String, dynamic>,
    ).copyWith(displayName: displayName);
    await _tokenStorage.save(token);
    return token;
  }

  Future<void> logout() async {
    await _tokenStorage.delete();
  }

  Future<AuthToken> refreshToken(String refreshToken) async {
    final formOptions = Options(
      contentType: Headers.formUrlEncodedContentType,
    );

    // Endpoint default untuk refresh token (sesuaikan dengan backend jika beda)
    final response = await _dio.post(
      '/auth/api/v1/refresh',
      data: {
        'refresh_token': refreshToken,
      },
      options: formOptions,
    );

    final token = AuthToken.fromJson(
      response.data['data'] as Map<String, dynamic>,
    );
    
    // Simpan token baru
    await _tokenStorage.save(token);
    return token;
  }

  Future<AuthToken?> getStoredToken() => _tokenStorage.read();
}
