import 'package:dio/dio.dart';
import 'package:core_auth/core_auth.dart';
import 'package:core_network/core_network.dart';
import 'package:file_picker/file_picker.dart';
import '../models/complaint_model.dart';
import '../models/perjanjian_model.dart';

/// Repository untuk fitur Komplain / Pengaduan Sewa Aset.
///
/// API path: /api/v1/mobile/complaints → di-proxy ke rental-service
class SewaAsetComplaintRepository {
  SewaAsetComplaintRepository({Dio? dio})
      : _dio = dio ?? ApiClient.instance(tokenStorage: TokenStorage());

  final Dio _dio;

  static const _base = '/api/v1/mobile/complaints';
  static const _applicationsPath = '/api/v1/mobile/applications/my-applications';
  static const _agreementsPath = '/api/v1/mobile/agreements/my-agreements';

  /// Resolve taxpayer_id dari rental-service melalui endpoint my-applications.
  /// JWT sub adalah user_id di auth-service, bukan taxpayer_id di rental-service.
  Future<int?> _resolveTaxpayerId() async {
    try {
      final resp = await _dio.get(
        _applicationsPath,
        queryParameters: {'page': 1, 'per_page': 1},
      );
      final meta = resp.data?['meta'];
      if (meta is Map) {
        final id = int.tryParse(meta['taxpayer_id']?.toString() ?? '');
        if (id != null && id > 0) return id;
      }
    } on DioException {
      // ignore
    } catch (_) {
      // ignore
    }
    return null;
  }

  /// GET /api/v1/mobile/agreements/my-agreements
  /// Daftar perjanjian sewa aktif milik pengguna yang login.
  Future<List<PerjanjianModel>> getMyAgreements() async {
    try {
      final resp = await _dio.get(
        _agreementsPath,
        queryParameters: {'page': 1, 'per_page': 50},
      );
      final raw = resp.data;
      final list = (raw is Map && raw['data'] is List)
          ? raw['data'] as List<dynamic>
          : <dynamic>[];
      return list
          .cast<Map<String, dynamic>>()
          .map(PerjanjianModel.fromJson)
          .toList();
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  /// GET /api/v1/mobile/complaints
  /// Daftar komplain milik masyarakat yang login.
  Future<List<ComplaintModel>> getComplaints({
    String? status,
    int page = 1,
    int perPage = 25,
  }) async {
    try {
      final taxpayerId = await _resolveTaxpayerId();
      final params = <String, dynamic>{
        if (taxpayerId != null) 'taxpayer_id': taxpayerId,
        if (status != null) 'status': status,
        'page': page,
        'per_page': perPage,
      };
      final resp = await _dio.get(_base, queryParameters: params);
      final raw = resp.data;
      final list = (raw is Map && raw['data'] is List)
          ? raw['data'] as List<dynamic>
          : (raw is List ? raw : <dynamic>[]);
      return list
          .cast<Map<String, dynamic>>()
          .map(ComplaintModel.fromJson)
          .toList();
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  /// GET /api/v1/mobile/complaints/{id}
  Future<ComplaintModel> getComplaint(int id) async {
    try {
      final resp = await _dio.get('$_base/$id');
      final raw = resp.data;
      final data = (raw is Map && raw['data'] is Map)
          ? raw['data'] as Map<String, dynamic>
          : raw as Map<String, dynamic>;
      return ComplaintModel.fromJson(data);
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  /// POST /api/v1/mobile/complaints
  /// Ajukan komplain baru.
  Future<ComplaintModel> submitComplaint({
    required String subject,
    required String description,
    required String referenceType,
    required int referenceId,
    String? attachmentUrl,
  }) async {
    try {
      final taxpayerId = await _resolveTaxpayerId();
      final body = <String, dynamic>{
        if (taxpayerId != null) 'taxpayer_id': taxpayerId,
        'reference_type': referenceType,
        'reference_id': referenceId,
        'subject': subject,
        'description': description,
        if (attachmentUrl != null) 'attachment_url': attachmentUrl,
      };
      final resp = await _dio.post(_base, data: body);
      final raw = resp.data;
      final data = (raw is Map && raw['data'] is Map)
          ? raw['data'] as Map<String, dynamic>
          : raw as Map<String, dynamic>;
      return ComplaintModel.fromJson(data);
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  /// POST /api/v1/mobile/complaints/upload
  /// Upload file lampiran ke S3, kembalikan URL publik.
  Future<String> uploadAttachment(PlatformFile file) async {
    try {
      final formData = FormData.fromMap({
        'file': await MultipartFile.fromFile(
          file.path!,
          filename: file.name,
        ),
      });
      final resp = await _dio.post(
        '$_base/upload',
        data: formData,
        options: Options(contentType: 'multipart/form-data'),
      );
      final raw = resp.data;
      if (raw is Map<String, dynamic> && raw['url'] is String) {
        return raw['url'] as String;
      }
      throw Exception('Response tidak mengandung URL');
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }
}
