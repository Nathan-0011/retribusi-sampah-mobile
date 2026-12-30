import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'models/auth_token.dart';

class TokenStorage {
  /// Singleton — ensures the in-memory cache is shared across the whole app.
  static final TokenStorage _instance = TokenStorage._internal();
  factory TokenStorage({FlutterSecureStorage? storage}) {
    if (storage != null) {
      _instance._storage = storage;
    }
    return _instance;
  }
  TokenStorage._internal()
      : _storage = const FlutterSecureStorage(
          aOptions: AndroidOptions(encryptedSharedPreferences: true),
        );

  static const _key = 'auth_token';

  FlutterSecureStorage _storage;

  /// In-memory fallback for platforms where secure storage keyring is unavailable
  /// (e.g. Linux/WSL2 without a desktop keyring daemon).
  AuthToken? _memoryCache;

  Future<void> save(AuthToken token) async {
    _memoryCache = token;
    try {
      await _storage.write(key: _key, value: jsonEncode(token.toJson()));
    } catch (_) {
      // Keyring not available (e.g. WSL2) — token kept in memory only.
    }
  }

  Future<AuthToken?> read() async {
    if (_memoryCache != null) return _memoryCache;
    try {
      final raw = await _storage.read(key: _key);
      if (raw == null) return null;
      final token = AuthToken.fromJson(jsonDecode(raw) as Map<String, dynamic>);
      _memoryCache = token;
      return token;
    } catch (_) {
      return null;
    }
  }

  Future<void> delete() async {
    _memoryCache = null;
    try {
      await _storage.delete(key: _key);
    } catch (_) {}
  }
}
