import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:core_auth/core_auth.dart';
import 'package:jwt_decoder/jwt_decoder.dart';
import '../models/tagihan_summary.dart';

class DashboardRepository {
  const DashboardRepository(this._dio);

  final Dio _dio;

  static const _billsBase = '/bills/api/v1/bills';

  Future<int?> _resolveTaxpayerId() async {
    try {
      final token = await TokenStorage().read();
      if (token == null) return null;

      final claims = JwtDecoder.decode(token.accessToken);
      final sub = claims['sub'];
      final id = int.tryParse(sub?.toString() ?? '');
      if (id != null && id > 0) return id;
    } catch (_) {
      // ignore
    }
    return null;
  }

  Future<DashboardSummary> fetchSummary() async {
    final taxpayerId = await _resolveTaxpayerId();
    final response = await _dio.get(
      _billsBase,
      queryParameters: {
        if (taxpayerId != null) 'taxpayer_id': taxpayerId,
        'page': 1,
        'per_page': 50,
      },
    );
    final raw = response.data;
    final rawList = raw is Map<String, dynamic> ? raw['data'] : raw;
    final list = rawList is List
        ? rawList.cast<Map<String, dynamic>>()
        : <Map<String, dynamic>>[];
    final items = list.map(TagihanItem.fromJson).toList();
    return DashboardSummary(items);
  }

  /// Ambil tagihan + taxpayer_id dari meta response.
  /// Mengembalikan hasil kosong (bukan throw) jika user baru belum punya tagihan.
  Future<MyBillsResult> fetchMyBillsWithMeta() async {
    try {
      final response = await _dio.get('/api/v1/mobile/bills/my-bills');
      final body = response.data as Map<String, dynamic>;
      final rawList = body['data'] as List? ?? [];
      final items = rawList
          .cast<Map<String, dynamic>>()
          .map(TagihanItem.fromJson)
          .toList();
      final meta = body['meta'] as Map<String, dynamic>?;
      final taxpayerId = meta?['taxpayer_id']?.toString();
      return MyBillsResult(bills: items, taxpayerId: taxpayerId);
    } on DioException catch (e) {
      // 404 = taxpayer belum punya tagihan; 422/403 = tidak ada data terkait akun
      // Perlakukan semua kasus ini sebagai data kosong, bukan error
      final status = e.response?.statusCode;
      if (status == 404 || status == 422 || status == 403) {
        return const MyBillsResult(bills: [], taxpayerId: null);
      }
      rethrow;
    }
  }

  /// Ambil profil wajib pajak berdasarkan taxpayer_id dari DB tax_payers.
  /// Endpoint: GET /api/v1/mobile/taxpayers/{id}
  Future<TaxpayerProfile?> fetchTaxpayerById(String taxpayerId) async {
    try {
      final response =
          await _dio.get('/api/v1/mobile/taxpayers/$taxpayerId');
      return TaxpayerProfile.fromJson(
          response.data as Map<String, dynamic>);
    } catch (e) {
      debugPrint('[DashboardRepository] fetchTaxpayerById error: $e');
      return null;
    }
  }

  /// Ambil daftar tagihan milik user yang sedang login.
  Future<List<TagihanItem>> fetchMyBills() async {
    final result = await fetchMyBillsWithMeta();
    return result.bills;
  }
}
