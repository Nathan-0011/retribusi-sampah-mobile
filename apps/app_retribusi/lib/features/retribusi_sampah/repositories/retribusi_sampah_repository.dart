import 'package:core_auth/core_auth.dart';
import 'package:core_network/core_network.dart';
import 'package:dio/dio.dart';
import '../../dashboard/models/tagihan_summary.dart';
import '../models/tarif_sampah_model.dart';
import '../models/langganan_sampah_model.dart';
import '../models/tagihan_sampah_model.dart';

/// Repository untuk fitur Retribusi Sampah
///
/// Endpoint:
/// - Tagihan    : /bills/api/v1/mobile/bills/my-bills (filter SAMPAH)
/// - Tarif Zona : /garbage-collection/api/v1/mobile/garbage/tariff-zones
/// - Langganan  : /garbage-collection/api/v1/mobile/garbage/subscriptions
class RetribusiSampahRepository {
  RetribusiSampahRepository({Dio? dio})
      : _dio = dio ?? ApiClient.instance(tokenStorage: TokenStorage());

  final Dio _dio;

  static const _gcBase = '/garbage-collection/api/v1/mobile/garbage';

  // ── Tagihan ────────────────────────────────────────────────────────────────

  /// Ambil tagihan sampah milik user (belum dibayar, terbaru [limit]).
  Future<({List<TagihanItem> items, int total})> getMySampahBills({
    int limit = 5,
  }) async {
    try {
      final resp = await _dio.get(
        '/bills/api/v1/mobile/bills/my-bills',
        queryParameters: {'page': 1, 'per_page': 50},
      );
      final body = resp.data as Map<String, dynamic>;
      final list = (body['data'] as List? ?? []).cast<Map<String, dynamic>>();
      final all = list.map(TagihanItem.fromJson).toList();
      final sampahBills = all.where((t) => t.category == 'SAMPAH').toList();
      final limited = sampahBills.take(limit).toList();
      return (items: limited, total: sampahBills.length);
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  // ── Tarif Zona ─────────────────────────────────────────────────────────────

  /// Daftar zona tarif retribusi sampah.
  Future<List<TarifSampahModel>> getTarifZones() async {
    try {
      final resp = await _dio.get('$_gcBase/tariff-zones');
      final body = resp.data;
      final List<dynamic> list;
      if (body is Map<String, dynamic> && body['ok'] == true) {
        list = (body['data'] as List? ?? []);
      } else if (body is List) {
        list = body;
      } else {
        list = [];
      }
      return list.cast<Map<String, dynamic>>().map(TarifSampahModel.fromJson).toList();
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  // ── Langganan ──────────────────────────────────────────────────────────────

  /// Daftar langganan milik user yang login.
  Future<({List<LanggananSampahModel> items, int total})> getLangganan({
    String? status,
    int page = 1,
    int perPage = 20,
  }) async {
    try {
      final resp = await _dio.get(
        '$_gcBase/subscriptions',
        queryParameters: {
          'page': page,
          'per_page': perPage,
          if (status != null) 'status': status,
        },
      );
      final body = resp.data;
      final List<dynamic> list;
      int total = 0;
      if (body is Map<String, dynamic> && body['ok'] == true) {
        list = (body['data'] as List? ?? []);
        final meta = body['meta'] as Map<String, dynamic>?;
        total = (meta?['total'] as num?)?.toInt() ?? list.length;
      } else if (body is List) {
        list = body;
        total = list.length;
      } else {
        list = [];
      }
      final items = list
          .cast<Map<String, dynamic>>()
          .map(LanggananSampahModel.fromJson)
          .toList();
      return (items: items, total: total);
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  /// Buat langganan baru.
  Future<LanggananSampahModel> createLangganan({
    required int tariffZoneId,
    required String address,
    String? notes,
  }) async {
    try {
      final resp = await _dio.post(
        '$_gcBase/subscriptions',
        data: {
          'tariff_zone_id': tariffZoneId,
          'address': address,
          if (notes != null && notes.isNotEmpty) 'notes': notes,
        },
      );
      final body = resp.data;
      final json = body is Map<String, dynamic> && body['data'] is Map
          ? body['data'] as Map<String, dynamic>
          : body as Map<String, dynamic>;
      return LanggananSampahModel.fromJson(json);
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  // ── Tagihan Sampah ─────────────────────────────────────────────────────────

  /// Daftar tagihan sampah milik user yang login.
  /// [status]: null = semua, 'UNPAID', 'PAID', 'VOID'
  Future<({List<TagihanSampahModel> items, int total, double totalUnpaid})>
      getTagihanSampah({
    String? status,
    int page = 1,
    int perPage = 25,
  }) async {
    try {
      final resp = await _dio.get(
        '$_gcBase/bills',
        queryParameters: {
          'page': page,
          'per_page': perPage,
          if (status != null) 'status': status,
        },
      );
      final body = resp.data;
      final List<dynamic> list;
      int total = 0;
      double totalUnpaid = 0;
      if (body is Map<String, dynamic> && body['ok'] == true) {
        list = (body['data'] as List? ?? []);
        final meta = body['meta'] as Map<String, dynamic>?;
        total = (meta?['total'] as num?)?.toInt() ?? list.length;
        totalUnpaid =
            double.tryParse(meta?['total_unpaid']?.toString() ?? '0') ?? 0;
      } else {
        list = [];
      }
      final items = list
          .cast<Map<String, dynamic>>()
          .map(TagihanSampahModel.fromJson)
          .toList();
      return (items: items, total: total, totalUnpaid: totalUnpaid);
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  /// Detail tagihan sampah by ID (enriched via BillResource).
  Future<TagihanSampahModel> getTagihanSampahDetail(int id) async {
    try {
      final resp = await _dio.get('$_gcBase/bills/$id');
      final body = resp.data;
      final json = body is Map<String, dynamic> && body['data'] is Map
          ? body['data'] as Map<String, dynamic>
          : body as Map<String, dynamic>;
      return TagihanSampahModel.fromJson(json);
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  // ── Summary ────────────────────────────────────────────────────────────────

  /// Ringkasan statistik Retribusi Sampah.
  Future<RetribusiSampahSummary> getSummary() async {
    final (billResult, langgananResult) = await (
      getMySampahBills(limit: 100),
      getLangganan(status: 'ACTIVE', perPage: 1),
    ).wait;
    return RetribusiSampahSummary(
      tagihanBaru: billResult.total,
      langgananAktif: langgananResult.total,
    );
  }
}

class RetribusiSampahSummary {
  const RetribusiSampahSummary({
    required this.tagihanBaru,
    this.langgananAktif = 0,
  });

  final int tagihanBaru;
  final int langgananAktif;
}
