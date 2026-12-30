import 'package:dio/dio.dart';
import 'package:core_auth/core_auth.dart';
import 'package:core_network/core_network.dart';
import 'package:jwt_decoder/jwt_decoder.dart';
import '../models/aset_available_model.dart';
import '../models/aset_detail_model.dart';
import '../models/catalog_item_model.dart';
import '../models/permohonan_document_model.dart';
import '../models/permohonan_model.dart';
import '../models/sewa_aset_summary.dart';
import '../models/tarif_model.dart';

/// Repository untuk fitur Permohonan Sewa.
///
/// Arsitektur backend berbasis microservice + nginx gateway:
/// - Setup Config: /setup-config/api/v1/...
/// - Assets:       /assets/api/v1/...
/// - Rentals:      /rentals/api/v1/...
class PermohonanRepository {
  PermohonanRepository({Dio? dio})
      : _dio = dio ?? ApiClient.instance(tokenStorage: TokenStorage());

  final Dio _dio;

  static const _setupConfigCatalog = '/setup-config/api/v1/catalog';
  // BUG FIX: Gunakan mobile gateway endpoint agar middleware MOBILE_RETRIBUSI terpenuhi
  static const _base = '/api/v1/mobile/applications';
  static const _mePath = '/api/me';

  // ignore: unused_element
  Future<int?> _resolveTaxpayerId() async {
    // Untuk mobile masyarakat, `sub` JWT dari auth-service adalah `user_id` (int).
    // Di rental-service field `taxpayer_id` juga bertipe integer, sehingga kita
    // gunakan `sub` sebagai taxpayer_id agar request valid.
    try {
      final token = await TokenStorage().read();
      if (token != null) {
        final claims = JwtDecoder.decode(token.accessToken);
        final sub = claims['sub'];
        final id = int.tryParse(sub?.toString() ?? '');
        if (id != null && id > 0) return id;
      }
    } catch (_) {
      // ignore
    }

    try {
      final resp = await _dio.get(_mePath);
      final id = int.tryParse(resp.data?['sub']?.toString() ?? '');
      if (id != null && id > 0) return id;
    } on DioException {
      // ignore
    } catch (_) {
      // ignore
    }

    return null;
  }

  // ── Summary ────────────────────────────────────────────────────────────────

  /// GET /api/v1/mobile/applications/summary
  ///
  /// Ringkasan statistik: aset aktif + permohonan sedang diproses
  Future<SewaAsetSummary> getSummary() async {
    try {
      final resp = await _dio.get('$_base/summary');
      return SewaAsetSummary.fromJson(resp.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  // ── Catalog ────────────────────────────────────────────────────────────────

  Future<List<CatalogItem>> getCatalogPurposes() =>
      _getSetupConfigCatalog('RENTAL_PURPOSE');

  Future<List<CatalogItem>> getCatalogPeriodicities() =>
      _getSetupConfigCatalog('RENTAL_PERIODICITY');

  Future<List<CatalogItem>> getCatalogApplicationTypes() =>
      _getSetupConfigCatalog('APPLICATION_TYPE');

  Future<List<CatalogItem>> getCatalogDocumentTypes() =>
      _getSetupConfigCatalog('DOCUMENT_TYPE');

  Future<List<CatalogItem>> _getSetupConfigCatalog(String type) async {
    try {
      final resp = await _dio.get(
        _setupConfigCatalog,
        queryParameters: {
          'type': type,
          'status': 'ACTIVE',
          'limit': 200,
          'offset': 0,
        },
      );

      final data = resp.data;
      final rawData = data is Map<String, dynamic> ? data['data'] : null;
      final list = switch (rawData) {
        List _ => rawData,
        Map _ => (rawData['items'] as List? ?? []),
        _ => <dynamic>[],
      };

      return list
          .cast<Map<String, dynamic>>()
          .map(CatalogItem.fromJson)
          .toList();
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  // ── Aset Tersedia ──────────────────────────────────────────────────────────

  Future<List<AsetAvailable>> getAvailableAssets() async {
    try {
      // BUG FIX: Gunakan endpoint mobile gateway dengan auth MOBILE_RETRIBUSI
      // Bukan langsung ke asset-service (/assets/api/v1/assets)
      final resp = await _dio.get('$_base/assets');

      final data = resp.data;
      final rawData = data is Map<String, dynamic> ? data['data'] : null;
      final list = switch (rawData) {
        List items => items,
        Map m => (m['items'] as List? ?? []),
        _ => <dynamic>[],
      };

      return list
          .cast<Map<String, dynamic>>()
          .map(AsetAvailable.fromJson)
          .toList();
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  /// Detail lengkap satu aset termasuk foto-foto.
  ///
  /// GET /api/v1/mobile/assets/{id}
  /// → proxy ke asset-service: GET /api/v1/assets/{id}
  Future<AsetDetail> getAsetDetail(int id) async {
    try {
      final resp = await _dio.get('/api/v1/mobile/assets/$id');
      return AsetDetail.fromJson(resp.data['data'] as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  /// Daftar tarif individual semua aset (atau satu aset jika assetId diberikan).
  ///
  /// GET /api/v1/mobile/individual-tariffs
  /// → proxy ke asset-service: GET /api/v1/individual-tariffs
  Future<List<TarifAset>> getIndividualTariffs({int? assetId}) async {
    try {
      final resp = await _dio.get(
        '/api/v1/mobile/individual-tariffs',
        queryParameters: {
          'limit': 200,
          if (assetId != null) 'asset_id': assetId,
        },
      );
      final data = resp.data['data'] as Map<String, dynamic>;
      final items = data['items'] as List<dynamic>? ?? [];
      return items
          .map((e) => TarifAset.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  // ── Permohonan CRUD ────────────────────────────────────────────────────────

  /// Daftar permohonan milik user yang login
  Future<({List<PermohonanModel> items, int total})> getMyApplications({
    String? status,
    int page = 1,
    int perPage = 20,
  }) async {
    try {
      final resp = await _dio.get(
        '$_base/my-applications',
        queryParameters: {
          'page': page,
          'per_page': perPage,
          if (status != null) 'status': status,
        },
      );
      final data = resp.data;
      final rawData = data is Map<String, dynamic> ? data['data'] : null;
      final list = switch (rawData) {
        List items => items,
        Map m => (m['items'] as List? ?? []),
        _ => <dynamic>[],
      };
      
      final items = list
          .cast<Map<String, dynamic>>()
          .map(PermohonanModel.fromJson)
          .toList();
      final total = (data['meta']?['total'] as int?) ?? items.length;
      return (items: items, total: total);
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  /// Detail satu permohonan
  Future<PermohonanModel> getDetail(int id) async {
    try {
      final resp = await _dio.get('$_base/my-applications/$id');
      return PermohonanModel.fromJson(
          resp.data['data'] as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  /// Buat permohonan baru (status DRAFT)
  ///
  /// BUG FIX: Endpoint diperbaiki ke mobile gateway:
  ///   POST /api/v1/mobile/applications/my-applications
  /// taxpayer_id di-resolve otomatis dari JWT di backend (tidak perlu dikirim)
  Future<PermohonanModel> create({
    required int assetId,
    required String applicationType,
    int? purposeId,
    int? periodicityId,
    required int durationValue,
    required String durationUnit,
    String? notes,
    int? taxpayerPreviousId,
  }) async {
    try {
      final resp = await _dio.post(
        '$_base/my-applications',
        data: {
          'asset_id': assetId,
          'application_type': applicationType,
          if (purposeId != null) 'purpose_id': purposeId,
          if (periodicityId != null) 'periodicity_id': periodicityId,
          'duration_value': durationValue,
          'duration_unit': durationUnit,
          if (notes != null && notes.isNotEmpty) 'notes': notes,
          if (taxpayerPreviousId != null)
            'taxpayer_previous_id': taxpayerPreviousId,
        },
      );
      return PermohonanModel.fromJson(
          resp.data['data'] as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  /// Submit permohonan dari draft → submitted
  ///
  /// BUG FIX: POST /api/v1/mobile/applications/my-applications/{id}/submit
  Future<void> submit(int id) async {
    try {
      await _dio.post('$_base/my-applications/$id/submit');
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  /// Batalkan permohonan
  ///
  /// BUG FIX: DELETE /api/v1/mobile/applications/my-applications/{id}
  Future<void> cancel(int id, {required String reason}) async {
    try {
      await _dio.delete(
        '$_base/my-applications/$id',
        data: {'reason': reason},
      );
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  // ── Dokumen ───────────────────────────────────────────────────────────────

  /// Upload dokumen ke permohonan (multipart/form-data).
  ///
  /// POST /api/v1/mobile/applications/my-applications/{id}/documents
  /// - [filePath]  : path file lokal yang akan diupload
  /// - [fileName]  : nama file yang akan tampil di server
  /// - [documentTypeId] : ID jenis dokumen dari catalog DOCUMENT_TYPE
  /// - [notes]     : catatan opsional
  Future<PermohonanDocument> addDocument({
    required int applicationId,
    required int documentTypeId,
    required String filePath,
    required String fileName,
    String? notes,
  }) async {
    try {
      final formData = FormData.fromMap({
        'document_type_id': documentTypeId,
        'file': await MultipartFile.fromFile(filePath, filename: fileName),
        if (notes != null && notes.isNotEmpty) 'notes': notes,
      });
      final resp = await _dio.post(
        '$_base/my-applications/$applicationId/documents',
        data: formData,
      );
      return PermohonanDocument.fromJson(
          resp.data['data'] as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  /// Hapus dokumen dari permohonan.
  ///
  /// DELETE /api/v1/mobile/applications/my-applications/{id}/documents/{documentId}
  Future<void> deleteDocument({
    required int applicationId,
    required int documentId,
  }) async {
    try {
      await _dio.delete(
          '$_base/my-applications/$applicationId/documents/$documentId');
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }
}
