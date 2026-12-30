import 'package:dio/dio.dart';
import 'package:core_auth/core_auth.dart';
import 'package:core_network/core_network.dart';
import 'package:jwt_decoder/jwt_decoder.dart';

class BillRepository {
  BillRepository({Dio? dio})
      : _dio = dio ?? ApiClient.instance(tokenStorage: TokenStorage());

  final Dio _dio;

  static const _myBillsBase = '/bills/api/v1/mobile/bills/my-bills';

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

  /// Fetch semua tagihan user dari my-bills endpoint (lintas jenis retribusi)
  Future<List<Map<String, dynamic>>> getBills({String? kategori}) async {
    try {
      final response = await _dio.get(
        _myBillsBase,
        queryParameters: {
          'page': 1,
          'per_page': 50,
          if (kategori == 'PASAR') 'source_type': 'traditional',
          if (kategori == 'ASET') 'source_type': 'rental',
          if (kategori == 'SAMPAH') 'source_type': 'garbage',
        },
      );

      final raw = response.data;
      final data = raw is Map<String, dynamic> ? raw['data'] : raw;
      final list = data is List ? data : <dynamic>[];
      return list.cast<Map<String, dynamic>>();
    } on DioException catch (e) {
      // 404/422/403 = user belum punya tagihan, bukan error sebenarnya
      final status = e.response?.statusCode;
      if (status == 404 || status == 422 || status == 403) {
        return [];
      }
      rethrow;
    }
  }

  /// Get detail tagihan by ID
  Future<Map<String, dynamic>> getBillDetail(String billId) async {
    try {
      final response = await _dio.get('/bills/api/v1/bills/$billId');
      final raw = response.data;
      if (raw is Map<String, dynamic> && raw['data'] is Map<String, dynamic>) {
        return (raw['data'] as Map<String, dynamic>);
      }
      return raw as Map<String, dynamic>;
    } catch (e) {
      rethrow;
    }
  }
}
