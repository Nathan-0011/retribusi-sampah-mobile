import 'package:dio/dio.dart';
import 'package:core_auth/core_auth.dart';
import 'package:core_network/core_network.dart';
import '../../dashboard/models/tagihan_summary.dart';
import '../models/kontrak_pasar_model.dart';
import '../models/pasar_bill_model.dart';
import '../models/pasar_model.dart';
import '../models/periodicity_model.dart';
import '../models/pkl_registration_model.dart';
import '../models/stall_tariff_model.dart';

/// Repository untuk fitur Retribusi Pasar
///
/// Endpoint:
/// - Kontrak/SIP : /traditional/api/v1/mobile/applications
/// - Tagihan     : /api/v1/mobile/bills/my-bills  (filter category=PASAR)
/// - Pasar       : /traditional/api/v1/mobile/markets
/// - Lapak/Stall : /traditional/api/v1/mobile/markets/{id}/stalls
class RetribusiPasarRepository {
  RetribusiPasarRepository({Dio? dio})
      : _dio = dio ?? ApiClient.instance(tokenStorage: TokenStorage());

  final Dio _dio;

  static const _applicationsBase = '/traditional/api/v1/mobile/applications';
  static const _marketsBase = '/traditional/api/v1/mobile/markets';

  // ── Kontrak / SIP ──────────────────────────────────────────────────────────

  /// Ambil semua kontrak/SIP milik user yang login.
  /// [perPage] max items (default 25)
  Future<({List<KontrakPasarModel> items, int total})> getMyKontrak({
    int perPage = 25,
    int page = 1,
  }) async {
    try {
      final resp = await _dio.get(
        _applicationsBase,
        queryParameters: {'per_page': perPage, 'page': page},
      );
      final body = resp.data as Map<String, dynamic>;
      final list = (body['data'] as List? ?? []).cast<Map<String, dynamic>>();
      final items = list.map(KontrakPasarModel.fromJson).toList();
      final total = (body['meta']?['total'] as num?)?.toInt() ?? items.length;
      return (items: items, total: total);
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  /// Ambil kontrak terbaru (limited) untuk ditampilkan di dashboard.
  Future<List<KontrakPasarModel>> getRecentKontrak({int limit = 3}) async {
    final result = await getMyKontrak(perPage: limit, page: 1);
    return result.items;
  }

  /// Ambil taxpayer_id dari meta bills endpoint.
  Future<int?> getMyTaxpayerId() async {
    try {
      final resp = await _dio.get('/api/v1/mobile/bills/my-bills');
      final body = resp.data as Map<String, dynamic>;
      return (body['meta']?['taxpayer_id'] as num?)?.toInt();
    } on DioException {
      return null;
    }
  }

  /// Ambil profil wajib retribusi (NIK & nama) dari tax-payer service.
  /// GET /api/v1/mobile/taxpayers/{id}
  Future<({String nik, String name})?> getMyTaxpayerProfile() async {
    try {
      final taxpayerId = await getMyTaxpayerId();
      if (taxpayerId == null) return null;
      final resp = await _dio.get('/api/v1/mobile/taxpayers/$taxpayerId');
      final body = resp.data as Map<String, dynamic>;
      final data = body['data'] as Map<String, dynamic>? ?? {};
      return (
        nik: data['tax_identification_number'] as String? ?? '',
        name: data['full_name'] as String? ?? '',
      );
    } on DioException {
      return null;
    }
  }

  // ── PKL Registrations (Penempatan Pelataran) ──────────────────────────────

  /// Ambil riwayat permohonan penempatan pelataran milik user.
  /// GET /traditional/api/v1/traditional/pkl-registrations/taxpayer/{id}/history
  Future<List<PklRegistrationModel>> getMyPklRegistrations() async {
    try {
      final taxpayerId = await getMyTaxpayerId();
      if (taxpayerId == null) return [];
      final resp = await _dio.get(
        '/traditional/api/v1/traditional/pkl-registrations/taxpayer/$taxpayerId/history',
      );
      final body = resp.data as Map<String, dynamic>;
      final list = (body['data'] as List? ?? []).cast<Map<String, dynamic>>();
      return list.map(PklRegistrationModel.fromJson).toList();
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  /// Ajukan permohonan penempatan pelataran baru.
  /// POST /traditional/api/v1/traditional/pkl-registrations
  Future<PklRegistrationModel> submitPklRegistration({
    required int marketId,
    required int taxpayerId,
    required String taxpayerNik,
    required String taxpayerName,
    required int stallTariffId,
    required String businessDescription,
    String? zone,
    String? pklCode,
    int? stallId,
    String? notes,
  }) async {
    try {
      final resp = await _dio.post(
        '/traditional/api/v1/traditional/pkl-registrations',
        data: {
          'market_id': marketId,
          'taxpayer_id': taxpayerId,
          'taxpayer_nik': taxpayerNik,
          'taxpayer_name': taxpayerName,
          'stall_tariff_id': stallTariffId,
          'business_description': businessDescription,
          if (zone != null && zone.isNotEmpty) 'zone': zone,
          if (pklCode != null && pklCode.isNotEmpty) 'pkl_code': pklCode,
          if (stallId != null) 'stall_id': stallId,
          if (notes != null && notes.isNotEmpty) 'notes': notes,
        },
      );
      final body = resp.data as Map<String, dynamic>;
      final data = body['data'] as Map<String, dynamic>? ?? body;
      return PklRegistrationModel.fromJson(data);
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  /// Ambil daftar perioditas sewa dari setup-config catalog.
  /// GET /setup-config/api/v1/catalog?type=RENTAL_PERIODICITY&status=ACTIVE
  Future<List<PeriodicityModel>> getPeriodicities() async {
    try {
      final resp = await _dio.get(
        '/setup-config/api/v1/catalog',
        queryParameters: {
          'type': 'RENTAL_PERIODICITY',
          'status': 'ACTIVE',
          'limit': 100,
        },
      );
      final body = resp.data as Map<String, dynamic>;
      final list = (body['data'] as List? ?? []).cast<Map<String, dynamic>>();
      return list.map(PeriodicityModel.fromJson).toList();
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  /// Submit permohonan sewa lapak baru.
  /// POST /traditional/api/v1/traditional/applications
  Future<KontrakPasarModel> submitApplication({
    required int stallId,
    required int taxpayerId,
    String applicationType = 'new',
    String? purpose,
    String? periodicityId,
    int? durationValue,
    String? durationUnit,
    String? businessDescription,
    String? notes,
  }) async {
    try {
      final resp = await _dio.post(
        '/traditional/api/v1/traditional/applications',
        data: {
          'stall_id': stallId,
          'taxpayer_id': taxpayerId,
          'application_type': applicationType,
          if (purpose != null && purpose.isNotEmpty) 'purpose': purpose,
          if (businessDescription != null && businessDescription.isNotEmpty)
            'business_description': businessDescription,
          if (notes != null && notes.isNotEmpty) 'notes': notes,
          if (periodicityId != null && periodicityId.isNotEmpty)
            'periodicity_id': periodicityId,
          if (durationValue != null) 'duration_value': durationValue,
          if (durationUnit != null && durationUnit.isNotEmpty)
            'duration_unit': durationUnit,
        },
      );
      final body = resp.data as Map<String, dynamic>;
      return KontrakPasarModel.fromJson(body['data'] as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  /// Ajukan permohonan draft ke petugas.
  /// POST /traditional/api/v1/traditional/applications/{id}/submit
  Future<KontrakPasarModel> submitPermohonanDraft(int id) async {
    try {
      final resp = await _dio.post(
        '/traditional/api/v1/traditional/applications/$id/submit',
      );
      final body = resp.data as Map<String, dynamic>;
      return KontrakPasarModel.fromJson(body['data'] as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  /// Ambil detail permohonan/perjanjian termasuk dokumen.
  /// GET /traditional/api/v1/mobile/applications/{id}
  Future<KontrakPasarModel> getApplicationDetail(int id) async {
    try {
      final resp = await _dio.get('$_applicationsBase/$id');
      final body = resp.data as Map<String, dynamic>;
      return KontrakPasarModel.fromJson(body['data'] as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  // ── Tagihan Pasar ──────────────────────────────────────────────────────────

  /// Ambil tagihan retribusi pasar milik user (untuk dashboard ringkasan).
  /// Menggunakan endpoint my-bills lalu filter kategori PASAR.
  Future<({List<TagihanItem> items, int total})> getMyPasarBills({
    int limit = 5,
  }) async {
    try {
      final resp = await _dio.get('/api/v1/mobile/bills/my-bills');
      final body = resp.data as Map<String, dynamic>;
      final list = (body['data'] as List? ?? []).cast<Map<String, dynamic>>();
      final all = list.map(TagihanItem.fromJson).toList();
      final pasarBills = all.where((t) => t.category == 'PASAR').toList();
      final limited = pasarBills.take(limit).toList();
      return (items: limited, total: pasarBills.length);
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  /// Ambil tagihan retribusi pasar dari traditional service.
  /// Dikelompokkan menjadi Kios/Balairung dan Pelataran.
  /// [status] null = semua, 'UNPAID' = belum bayar, 'PAID' = lunas
  Future<({List<PasarBillModel> kiosBills, List<PasarBillModel> pelataranBills, int total})>
      getMyPasarBillsTraditional({String? status}) async {
    try {
      // Ambil taxpayer_id dari my-bills meta
      final taxpayerId = await getMyTaxpayerId();
      if (taxpayerId == null) {
        return (kiosBills: <PasarBillModel>[], pelataranBills: <PasarBillModel>[], total: 0);
      }

      final queryParams = <String, dynamic>{
        'per_page': 200,
        if (status != null) 'status': status,
      };

      final resp = await _dio.get(
        '/traditional/api/v1/traditional/bills',
        queryParameters: queryParams,
      );

      // Endpoint returns a plain list
      final data = resp.data;
      final list = (data is List
              ? data
              : (data is Map ? data['data'] as List? ?? [] : []))
          .cast<Map<String, dynamic>>();

      // Filter by current user's taxpayer_id
      final myBills = list
          .where((j) => (j['taxpayer_id'] as num?)?.toInt() == taxpayerId)
          .map(PasarBillModel.fromJson)
          .toList();

      final kiosBills = myBills.where((b) => b.isKiosOrBalairung).toList();
      final pelataranBills = myBills.where((b) => !b.isKiosOrBalairung).toList();

      return (kiosBills: kiosBills, pelataranBills: pelataranBills, total: myBills.length);
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  // ── Summary ────────────────────────────────────────────────────────────────

  /// Ringkasan statistik: hitung dari data kontrak
  Future<RetribusiPasarSummary> getSummary() async {
    final kontrakResult = await getMyKontrak(perPage: 100);
    final items = kontrakResult.items;

    final kontrakAktif = items.where((k) => k.isActive).length;
    final pasarAktif = items
        .where((k) => k.isActive)
        .map((k) => k.marketId)
        .toSet()
        .length;
    final permohonanBaru = items
        .where((k) => k.status.toLowerCase() == 'submitted' ||
            k.status.toLowerCase() == 'draft')
        .length;

    return RetribusiPasarSummary(
      kontrakAktif: kontrakAktif,
      pasarAktif: pasarAktif,
      permohonanBaru: permohonanBaru,
    );
  }

  // ── Pasar & Lapak ──────────────────────────────────────────────────────────

  /// Ambil daftar semua pasar aktif.
  Future<({List<PasarModel> items, int total})> getMarkets({
    String status = 'ACTIVE',
    int page = 1,
    int perPage = 50,
  }) async {
    try {
      final resp = await _dio.get(
        _marketsBase,
        queryParameters: {'status': status, 'page': page, 'per_page': perPage},
      );
      final body = resp.data as Map<String, dynamic>;
      final list = (body['data'] as List? ?? []).cast<Map<String, dynamic>>();
      final items = list.map(PasarModel.fromJson).toList();
      final total = (body['meta']?['total'] as num?)?.toInt() ?? items.length;
      return (items: items, total: total);
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  /// Ambil daftar lapak/kios dalam satu pasar.
  /// [stallType] filter opsional: KIOS, LOS_BASAH, LOS_KERING, PKL, BALAIRUNG, LAINNYA
  /// [status] filter opsional: ACTIVE, INACTIVE (default: ACTIVE)
  Future<({List<LapakModel> items, int total})> getMarketStalls(
    int marketId, {
    String? stallType,
    String? status,
    int page = 1,
    int perPage = 100,
  }) async {
    try {
      final queryParams = <String, dynamic>{
        'page': page,
        'per_page': perPage,
      };
      if (stallType != null) queryParams['stall_type'] = stallType;
      if (status != null) queryParams['status'] = status;

      final resp = await _dio.get(
        '$_marketsBase/$marketId/stalls',
        queryParameters: queryParams,
      );
      final body = resp.data as Map<String, dynamic>;
      final list = (body['data'] as List? ?? []).cast<Map<String, dynamic>>();
      final items = list.map(LapakModel.fromJson).toList();
      final total = (body['meta']?['total'] as num?)?.toInt() ?? items.length;
      return (items: items, total: total);
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  /// Ambil daftar tarif lapak.
  /// GET /traditional/api/v1/traditional/stall-tariffs
  Future<List<StallTariffModel>> getStallTariffs() async {
    try {
      final resp = await _dio.get(
        '/traditional/api/v1/traditional/stall-tariffs',
        queryParameters: {'per_page': 100},
      );
      final body = resp.data as Map<String, dynamic>;
      final list = (body['data'] as List? ?? []).cast<Map<String, dynamic>>();
      return list.map(StallTariffModel.fromJson).toList();
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }
}

/// Ringkasan statistik dashboard Retribusi Pasar untuk hero header
class RetribusiPasarSummary {
  const RetribusiPasarSummary({
    required this.kontrakAktif,
    required this.pasarAktif,
    required this.permohonanBaru,
  });

  final int kontrakAktif;
  final int pasarAktif;
  final int permohonanBaru;
}
