/// MOCK MOBILE AUTH REPOSITORY - untuk development tanpa backend
///
/// Credentials untuk testing:
/// - Username: admin
/// - Password: password
///
/// - Username: petugas@taput.local
/// - Password: password
///
/// - Username: admin@taput.local
/// - Password: password

import 'package:core_auth/core_auth.dart';

import 'mobile_auth_repository.dart';

class MockMobileAuthRepository implements MobileAuthRepository {
  MockMobileAuthRepository({required this.tokenStorage});

  final TokenStorage tokenStorage;

  /// Mock user credentials untuk testing
  static const _mockUsers = {
    'admin@taput.local': {
      'password': 'password',
      'id': 'admin-001',
      'display_name': 'Administrator',
      'username': 'admin@taput.local',
    },
    'petugas@taput.local': {
      'password': 'password',
      'id': 'petugas-001',
      'display_name': 'Petugas Lapangan',
      'username': 'petugas@taput.local',
    },
    'admin': {
      'password': 'password',
      'id': 'admin-001',
      'display_name': 'Administrator',
      'username': 'admin',
    },
  };

  @override
  Future<MobileLoginResult> login({
    required String username,
    required String password,
  }) async {
    // Simulate network delay
    await Future.delayed(const Duration(milliseconds: 800));

    final user = _mockUsers[username];

    if (user == null) {
      throw Exception('Username tidak ditemukan');
    }

    if (user['password'] != password) {
      throw Exception('Password salah');
    }

    // Create mock token
    final token = AuthToken(
      accessToken: 'mock-access-token-${DateTime.now().millisecondsSinceEpoch}',
      refreshToken: 'mock-refresh-token-${DateTime.now().millisecondsSinceEpoch}',
    );

    await tokenStorage.save(token);

    return MobileLoginResult(
      accessToken: token.accessToken,
      refreshToken: token.refreshToken,
      userId: user['id'] as String,
      displayName: user['display_name'] as String,
      username: user['username'] as String,
    );
  }

  @override
  Future<void> logout() => tokenStorage.delete();

  @override
  Future<AuthToken?> getStoredToken() => tokenStorage.read();
}
