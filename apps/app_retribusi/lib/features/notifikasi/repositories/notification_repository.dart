import 'package:dio/dio.dart';
import 'package:core_auth/core_auth.dart';
import 'package:core_network/core_network.dart';
import '../models/notification_model.dart';

/// Repository untuk fitur Notifikasi (mobile).
///
/// Routing nginx-gateway → notification-service (Laravel prefix /api):
///   GET  /notifications/api/v1/mobile/notifications           — daftar notifikasi (push only)
///   GET  /notifications/api/v1/mobile/notifications/{id}      — detail
///   POST /notifications/api/v1/mobile/notifications/{id}/read — tandai dibaca
///   POST /notifications/api/v1/mobile/notifications/read-all  — tandai semua dibaca
///
/// Endpoint mobile berbeda dari web (/v1/notifications) karena:
///   - Hanya menampilkan notifikasi channel=push
///   - taxpayer_id selalu dari JWT (tidak bisa di-override)
///   - Default limit lebih kecil (30) untuk hemat bandwidth
///
/// Response envelope:
///   { "ok": true, "data": { "total": N, "limit": N, "offset": N, "items": [...] } }
class NotificationRepository {
  NotificationRepository({Dio? dio})
      : _dio = dio ?? ApiClient.instance(tokenStorage: TokenStorage());

  final Dio _dio;

  static const _base = '/notifications/api/v1/mobile/notifications';

  /// Ambil daftar notifikasi milik user yang sedang login.
  /// Mengembalikan [items] dan [total] (jumlah keseluruhan di server).
  Future<({List<NotificationModel> items, int total})> getMyNotifications({
    int limit = 30,
    int offset = 0,
    String? status,
  }) async {
    try {
      final resp = await _dio.get(
        _base,
        queryParameters: {
          'limit': limit,
          'offset': offset,
          if (status != null) 'status': status,
        },
      );
      final body = resp.data as Map<String, dynamic>;
      final dataMap = body['data'] as Map<String, dynamic>;
      final list =
          (dataMap['items'] as List? ?? []).cast<Map<String, dynamic>>();
      final items = list.map(NotificationModel.fromJson).toList();
      final total = (dataMap['total'] as num?)?.toInt() ?? items.length;
      return (items: items, total: total);
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  /// Tandai satu notifikasi sudah dibaca.
  Future<void> markRead(int id) async {
    try {
      await _dio.post('$_base/$id/read');
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  /// Tandai semua notifikasi sudah dibaca.
  Future<void> markAllRead() async {
    try {
      await _dio.post('$_base/read-all');
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }
}
