import 'package:dio/dio.dart';
import 'token_storage.dart';
import 'auth_repository.dart';

class AuthInterceptor extends QueuedInterceptor {
  AuthInterceptor({
    required TokenStorage tokenStorage,
    required Dio dio,
  })  : _tokenStorage = tokenStorage,
        _dio = dio;

  final TokenStorage _tokenStorage;
  final Dio _dio;

  bool _isRefreshing = false;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final token = await _tokenStorage.read();
    if (token != null) {
      options.headers['Authorization'] = 'Bearer ${token.accessToken}';
      final tid = token.tenantId;
      if (tid.isNotEmpty) {
        options.headers['X-Tenant-Id'] = tid;
      }
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final statusCode = err.response?.statusCode;
    
    // Cegah infinite loop jika request refresh_token mengembalikan 401
    final isRefreshRequest = err.requestOptions.path.contains('/refresh');

    if (statusCode == 401 && !isRefreshRequest) {
      final token = await _tokenStorage.read();
      
      if (token != null && token.refreshToken.isNotEmpty) {
        if (!_isRefreshing) {
          _isRefreshing = true;
          
          try {
            // Gunakan instance dio baru untuk menghindari konflik interceptor
            final refreshDio = Dio(
              BaseOptions(
                baseUrl: _dio.options.baseUrl,
                headers: {
                  'Accept': 'application/json',
                  'Content-Type': 'application/x-www-form-urlencoded',
                },
              ),
            );
            
            final repo = AuthRepository(dio: refreshDio, tokenStorage: _tokenStorage);
            final newToken = await repo.refreshToken(token.refreshToken);
            
            _isRefreshing = false;
            
            // Retry request yang gagal dengan token baru
            final options = err.requestOptions;
            options.headers['Authorization'] = 'Bearer ${newToken.accessToken}';
            
            final retryResponse = await _dio.fetch(options);
            return handler.resolve(retryResponse);
          } catch (e) {
            _isRefreshing = false;
            // Jika refresh gagal (misal refreshToken expired), logout user
            await _tokenStorage.delete();
            return handler.next(err);
          }
        } else {
          // Jika sedang ada proses refresh yang berjalan,
          // tunggu sebentar lalu ambil token terbaru dan retry
          await Future.delayed(const Duration(milliseconds: 500));
          final latestToken = await _tokenStorage.read();
          if (latestToken != null) {
            final options = err.requestOptions;
            options.headers['Authorization'] = 'Bearer ${latestToken.accessToken}';
            try {
              final retryResponse = await _dio.fetch(options);
              return handler.resolve(retryResponse);
            } catch (e) {
              return handler.next(err);
            }
          }
        }
      } else {
        await _tokenStorage.delete();
      }
    } else if (statusCode == 401 && isRefreshRequest) {
      await _tokenStorage.delete();
    }
    
    handler.next(err);
  }
}
