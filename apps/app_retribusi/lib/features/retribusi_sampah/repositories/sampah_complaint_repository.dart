import 'package:dio/dio.dart';
import 'package:core_auth/core_auth.dart';
import 'package:core_network/core_network.dart';
import 'package:file_picker/file_picker.dart';
import '../../sewa_aset/models/complaint_model.dart';
import '../models/langganan_sampah_model.dart';

/// Repository untuk fitur Komplain / Pengaduan Retribusi Sampah.
///
/// API path: /garbage-collection/api/v1/mobile/garbage/complaints
class SampahComplaintRepository {
  SampahComplaintRepository({Dio? dio})
      : _dio = dio ?? ApiClient.instance(tokenStorage: TokenStorage());

  final Dio _dio;

  static const _gcBase = '/garbage-collection/api/v1/mobile/garbage';
  static const _base = '$_gcBase/complaints';
  static const _subscriptionsPath = '$_gcBase/subscriptions';

  /// Resolve taxpayer_id dari garbage-collection-service melalui subscriptions.
  /// JWT sub == taxpayer_id di garbage-collection-service, tersedia di tiap record.
  Future<int?> _resolveTaxpayerId() async {
    try {
      final resp = await _dio.get(
        _subscriptionsPath,
        queryParameters: {'page': 1, 'per_page': 1},
      );
      final raw = resp.data;
      if (raw is Map<String, dynamic> && raw['data'] is List) {
        final list = raw['data'] as List<dynamic>;
        if (list.isNotEmpty) {
          final first = list.first as Map<String, dynamic>;
          final id = int.tryParse(first['taxpayer_id']?.toString() ?? '');
          if (id != null && id > 0) return id;
        }
      }
    } on DioException {
      // ignore
    } catch (_) {
      // ignore
    }
    return null;
  }

  /// GET /garbage-collection/api/v1/mobile/garbage/subscriptions
  /// Daftar langganan aktif milik pengguna.
  Future<List<LanggananSampahModel>> getMySubscriptions() async {
    try {
      final resp = await _dio.get(
        _subscriptionsPath,
        queryParameters: {'page': 1, 'per_page': 50},
      );
      final raw = resp.data;
      final list = (raw is Map<String, dynamic> && raw['data'] is List)
          ? raw['data'] as List<dynamic>
          : <dynamic>[];
      return list
          .cast<Map<String, dynamic>>()
          .map(LanggananSampahModel.fromJson)
          .toList();
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  /// GET /garbage-collection/api/v1/mobile/garbage/complaints
  /// Daftar komplain milik pengguna yang login.
  Future<List<ComplaintModel>> getComplaints({
    String? status,
    int page = 1,
    int perPage = 25,
  }) async {
    try {
      final params = <String, dynamic>{
        if (status != null) 'status': status,
        'page': page,
        'per_page': perPage,
      };
      final resp = await _dio.get(_base, queryParameters: params);
      final raw = resp.data;
      final list = (raw is Map<String, dynamic> && raw['data'] is List)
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

  /// GET /garbage-collection/api/v1/mobile/garbage/complaints/{id}
  Future<ComplaintModel> getComplaint(int id) async {
    try {
      final resp = await _dio.get('$_base/$id');
      final raw = resp.data;
      final data = (raw is Map<String, dynamic> && raw['data'] is Map)
          ? raw['data'] as Map<String, dynamic>
          : raw as Map<String, dynamic>;
      return ComplaintModel.fromJson(data);
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  /// POST /garbage-collection/api/v1/mobile/garbage/complaints
  /// Ajukan komplain baru.
  Future<ComplaintModel> submitComplaint({
    required String subject,
    required String description,
    required String referenceType,
    required int referenceId,
    String? attachmentUrl,
  }) async {
    try {
      final body = <String, dynamic>{
        'reference_type': referenceType,
        'reference_id': referenceId,
        'subject': subject,
        'description': description,
        if (attachmentUrl != null) 'attachment_url': attachmentUrl,
      };
      final resp = await _dio.post(_base, data: body);
      final raw = resp.data;
      final data = (raw is Map<String, dynamic> && raw['data'] is Map)
          ? raw['data'] as Map<String, dynamic>
          : raw as Map<String, dynamic>;
      return ComplaintModel.fromJson(data);
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  /// POST /garbage-collection/api/v1/mobile/garbage/complaints/upload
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
