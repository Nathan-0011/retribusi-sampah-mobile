import 'package:dio/dio.dart';
import 'package:core_auth/core_auth.dart';
import 'package:core_network/core_network.dart';
import '../../dashboard/models/tagihan_summary.dart';

/// Repository untuk endpoint tagihan sewa aset
///
/// Base path: /api/v1/mobile/bills
class SewaAsetBillRepository {
  SewaAsetBillRepository({Dio? dio})
      : _dio = dio ?? ApiClient.instance(tokenStorage: TokenStorage());

  final Dio _dio;

  /// GET /api/v1/mobile/bills/my-asset-bills
  ///
  /// Tagihan sewa aset (source_type=rental) milik user yang login.
  /// [limit] max items dikembalikan (1-20, default 5)
  /// [status] filter: 'unpaid' | 'partial' | 'paid' | 'overdue' | 'void'
  Future<({List<TagihanItem> items, int total})> getMyAssetBills({
    int limit = 5,
    String? status,
  }) async {
    try {
      final resp = await _dio.get(
        '/api/v1/mobile/bills/my-asset-bills',
        queryParameters: {
          'limit': limit,
          if (status != null) 'status': status,
        },
      );
      final data = resp.data as Map<String, dynamic>;
      final list = (data['data'] as List? ?? []).cast<Map<String, dynamic>>();
      final items = list.map(TagihanItem.fromJson).toList();
      final total = (data['meta']?['total'] as num?)?.toInt() ?? items.length;
      return (items: items, total: total);
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }
}
