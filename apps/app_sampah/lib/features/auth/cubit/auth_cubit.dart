/// AUTH CUBIT - Business logic untuk authentication
///
/// Cubit ini handle:
/// - Login dengan email & password
/// - Logout
/// - Check auth status / token validation
/// - Simpan/load token dari secure storage

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:jwt_decoder/jwt_decoder.dart';

import '../data/mobile_auth_repository.dart';
import 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  AuthCubit({required MobileAuthRepository mobileAuthRepository})
      : _repo = mobileAuthRepository,
        super(const AuthInitial());

  final MobileAuthRepository _repo;

  Future<void> login({
    required String email,
    required String password,
  }) async {
    emit(const AuthLoading());
    try {
      final result = await _repo.login(username: email, password: password);
      emit(AuthSuccess(
        userId: result.userId,
        token: result.accessToken,
        userName: result.displayName,
      ));
    } catch (e) {
      emit(AuthFailure(message: _friendlyError(e)));
    }
  }

  Future<void> logout() async {
    try {
      await _repo.logout();
    } finally {
      emit(const AuthLoggedOut());
    }
  }

  Future<void> checkAuthStatus() async {
    emit(const AuthLoading());
    try {
      final stored = await _repo.getStoredToken();
      if (stored != null && !stored.isExpired) {
        final payload = JwtDecoder.decode(stored.accessToken);
        final userName = (payload['name'] as String?) ??
            (payload['preferred_username'] as String?) ??
            (payload['sub'] as String?) ??
            '';
        emit(AuthSuccess(
          userId: payload['sub']?.toString() ?? '',
          token: stored.accessToken,
          userName: userName,
        ));
      } else {
        emit(const AuthUnauthenticated());
      }
    } catch (_) {
      emit(const AuthUnauthenticated());
    }
  }

  String _friendlyError(Object e) {
    // If it's already a handled exception, return the message as-is
    if (e is AuthRepositoryException) {
      return e.message;
    }

    final msg = e.toString();

    // Handle DioException messages
    if (msg.contains('SocketException')) {
      return 'Tidak dapat terhubung ke server. Periksa koneksi internet Anda.';
    }
    if (msg.contains('Connection') || msg.contains('TimeoutException')) {
      return 'Koneksi timeout. Coba lagi.';
    }
    if (msg.contains('401') || msg.contains('Unauthorized')) {
      return 'Username atau password salah.';
    }
    if (msg.contains('422') || msg.contains('Unprocessable')) {
      return 'Data login tidak valid. Periksa kembali username dan password.';
    }

    return 'Login gagal: $msg';
  }
}
