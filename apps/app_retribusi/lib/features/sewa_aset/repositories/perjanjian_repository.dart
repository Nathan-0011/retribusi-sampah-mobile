import 'package:dio/dio.dart';
import 'package:core_auth/core_auth.dart';
import 'package:core_network/core_network.dart';
import '../models/perjanjian_model.dart';

/// Repository untuk endpoint perjanjian sewa aset (MOBILE_RETRIBUSI)
///
/// Base path: /api/v1/mobile/agreements
class PerjanjianRepository {
  PerjanjianRepository({Dio? dio})
      : _dio = dio ?? ApiClient.instance(tokenStorage: TokenStorage());

  final Dio _dio;

  static const _base = '/api/v1/mobile/agreements';

  /// GET /api/v1/mobile/agreements/my-agreements
  ///
  /// Daftar perjanjian milik user yang sedang login.
  /// [status] opsional: 'active' | 'pending_ratification' | 'terminated'
  Future<({List<PerjanjianModel> items, int total, int page, int lastPage})>
      getMyAgreements({
    String? status,
    int page = 1,
    int perPage = 20,
  }) async {
    try {
      final resp = await _dio.get(
        '$_base/my-agreements',
        queryParameters: {
          'page': page,
          'per_page': perPage,
          if (status != null) 'status': status,
        },
      );
      final data = resp.data as Map<String, dynamic>;
      final list = (data['data'] as List)
          .map((e) => PerjanjianModel.fromJson(e as Map<String, dynamic>))
          .toList();
      final meta = data['meta'] as Map<String, dynamic>;
      return (
        items: list,
        total: meta['total'] as int,
        page: meta['page'] as int,
        lastPage: meta['last_page'] as int,
      );
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  /// GET /api/v1/mobile/agreements/my-agreements/{id}
  Future<PerjanjianModel> getDetail(int id) async {
    try {
      final resp = await _dio.get('$_base/my-agreements/$id');
      final data = resp.data as Map<String, dynamic>;
      return PerjanjianModel.fromJson(data['data'] as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }
}
