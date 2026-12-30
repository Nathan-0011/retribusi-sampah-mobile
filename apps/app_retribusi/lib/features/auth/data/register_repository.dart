import 'package:dio/dio.dart';
import 'package:core_network/core_network.dart';
import 'package:core_auth/core_auth.dart';

/// Model untuk item dropdown (obligor type, wilayah)
class DropdownItem {
  final int id;
  final String name;

  const DropdownItem({required this.id, required this.name});

  @override
  String toString() => name;
}

/// Hasil check NIK
class NikCheckResult {
  final bool found;
  final bool hasAccount;
  final int? taxpayerId;
  final String? fullName;
  final String? message;

  const NikCheckResult({
    required this.found,
    required this.hasAccount,
    this.taxpayerId,
    this.fullName,
    this.message,
  });
}

/// Repository untuk proses pendaftaran akun masyarakat.
///
/// Tidak butuh JWT — semua endpoint adalah public atau menggunakan X-Tenant-Id saja.
class RegisterRepository {
  RegisterRepository() {
    _dio = ApiClient.create(tokenStorage: TokenStorage());
  }

  late final Dio _dio;

  // ── NIK Check ─────────────────────────────────────────────────────────────

  /// Cek apakah NIK sudah terdaftar sebagai wajib retribusi.
  Future<NikCheckResult> checkNik(String nik) async {
    try {
      final response = await _dio.post(
        '/api/v1/mobile/check-nik',
        data: {'nik': nik},
      );
      final data = response.data as Map<String, dynamic>;
      return NikCheckResult(
        found: data['found'] as bool? ?? false,
        hasAccount: data['has_account'] as bool? ?? false,
        taxpayerId: data['taxpayer_id'] as int?,
        fullName: data['full_name'] as String?,
        message: data['message'] as String?,
      );
    } on DioException catch (e) {
      final msg = _extractErrorMessage(e) ?? 'Gagal memeriksa NIK. Coba lagi.';
      throw Exception(msg);
    }
  }

  // ── Reference Data ────────────────────────────────────────────────────────

  /// Ambil daftar tipe wajib retribusi dari catalog OBLIGOR_TYPE.
  Future<List<DropdownItem>> getObligorTypes() async {
    try {
      final response = await _dio.get(
        '/setup-config/api/v1/catalog',
        queryParameters: {'type': 'OBLIGOR_TYPE', 'limit': 50, 'status': 'ACTIVE'},
      );
      final data = response.data as Map<String, dynamic>;
      final items = (data['data'] as List<dynamic>? ?? []);
      return items.map((item) => DropdownItem(
        id: item['item_id'] as int,
        name: item['name'] as String,
      )).toList();
    } on DioException catch (e) {
      final msg = _extractErrorMessage(e) ?? 'Gagal memuat tipe wajib retribusi.';
      throw Exception(msg);
    }
  }

  /// Konversi teks ALL CAPS ke Title Case (misal "SUMATERA UTARA" → "Sumatera Utara").
  static String _titleCase(String text) {
    return text.toLowerCase().replaceAllMapped(
      RegExp(r'\b\w'),
      (match) => match.group(0)!.toUpperCase(),
    );
  }

  /// Ambil daftar provinsi.
  Future<List<DropdownItem>> getProvinces() async {
    try {
      final response = await _dio.get('/setup-config/api/v1/geographic/provinces');
      final items = response.data as List<dynamic>? ?? [];
      return items.map((item) => DropdownItem(
        id: item['id'] as int,
        name: _titleCase(item['name'] as String),
      )).toList();
    } on DioException catch (e) {
      final msg = _extractErrorMessage(e) ?? 'Gagal memuat daftar provinsi.';
      throw Exception(msg);
    }
  }

  /// Ambil daftar kabupaten/kota berdasarkan provinsi.
  Future<List<DropdownItem>> getDistricts(int provinceId) async {
    try {
      final response = await _dio.get(
        '/setup-config/api/v1/geographic/districts',
        queryParameters: {'province_id': provinceId},
      );
      final items = response.data as List<dynamic>? ?? [];
      return items.map((item) => DropdownItem(
        id: item['id'] as int,
        name: _titleCase(item['name'] as String),
      )).toList();
    } on DioException catch (e) {
      final msg = _extractErrorMessage(e) ?? 'Gagal memuat daftar kabupaten/kota.';
      throw Exception(msg);
    }
  }

  /// Ambil daftar kecamatan berdasarkan kabupaten/kota.
  Future<List<DropdownItem>> getSubDistricts(int districtId) async {
    try {
      final response = await _dio.get(
        '/setup-config/api/v1/geographic/sub-districts',
        queryParameters: {'district_id': districtId},
      );
      final items = response.data as List<dynamic>? ?? [];
      return items.map((item) => DropdownItem(
        id: item['id'] as int,
        name: _titleCase(item['name'] as String),
      )).toList();
    } on DioException catch (e) {
      final msg = _extractErrorMessage(e) ?? 'Gagal memuat daftar kecamatan.';
      throw Exception(msg);
    }
  }

  /// Ambil daftar desa/kelurahan berdasarkan kecamatan.
  Future<List<DropdownItem>> getVillages(int subDistrictId) async {
    try {
      final response = await _dio.get(
        '/setup-config/api/v1/geographic/villages',
        queryParameters: {'sub_district_id': subDistrictId},
      );
      final items = response.data as List<dynamic>? ?? [];
      return items.map((item) => DropdownItem(
        id: item['id'] as int,
        name: _titleCase(item['name'] as String),
      )).toList();
    } on DioException catch (e) {
      final msg = _extractErrorMessage(e) ?? 'Gagal memuat daftar desa/kelurahan.';
      throw Exception(msg);
    }
  }

  // ── Registration ──────────────────────────────────────────────────────────

  /// Daftarkan akun baru.
  ///
  /// [taxpayerId]: set jika NIK sudah terdaftar (mode user-only)
  /// [taxpayerData]: set jika NIK belum terdaftar (mode full registration)
  Future<void> register({
    required String username,
    required String displayName,
    required String password,
    required String confirmPassword,
    int? taxpayerId,
    Map<String, dynamic>? taxpayerData,
  }) async {
    final body = <String, dynamic>{
      'tenant_id': AppConfig.tenantId,
      'app_code': AppConfig.appCode,
      'username': username,
      'display_name': displayName,
      'password': password,
      'confirm_password': confirmPassword,
      if (taxpayerId != null) 'taxpayer_id': taxpayerId,
      if (taxpayerData != null) ...taxpayerData,
    };

    try {
      await _dio.post('/api/v1/mobile/register', data: body);
    } on DioException catch (e) {
      final msg = _extractErrorMessage(e) ?? 'Pendaftaran gagal. Coba lagi.';
      throw Exception(msg);
    }
  }

  // ── Helper ─────────────────────────────────────────────────────────────────

  String? _extractErrorMessage(DioException e) {
    try {
      final data = e.response?.data;
      if (data is Map) {
        return data['message'] as String?;
      }
    } catch (_) {}
    return null;
  }
}
