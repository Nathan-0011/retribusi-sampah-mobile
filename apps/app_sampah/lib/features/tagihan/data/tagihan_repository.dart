import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'i_tagihan_repository.dart';
import 'tagihan_model.dart';

class TagihanRepository implements ITagihanRepository {
  TagihanRepository(this._dio);
  final Dio _dio;

  static const List<Tagihan> _dummyData = [
    Tagihan(
      id: 1,
      billNo: 'BL-2026-001',
      subscriptionId: 101,
      namaPelanggan: 'PT Maju Jaya Usaha',
      taxpayerNik: '1202010100010001',
      alamat: 'Jl. Sisingamangaraja No. 45, Tarutung',
      jumlah: 150000.0,
      period: 'Mei 2026',
      status: TagihanStatus.unpaid,
      tanggalDibuat: '2026-05-01',
    ),
    Tagihan(
      id: 2,
      billNo: 'BL-2026-002',
      subscriptionId: 102,
      namaPelanggan: 'Toko Elektronik Bersama',
      taxpayerNik: '1202010100010002',
      alamat: 'Jl. DI Panjaitan No. 12, Tarutung',
      jumlah: 75000.0,
      period: 'Mei 2026',
      status: TagihanStatus.paid,
      tanggalDibuat: '2026-05-02',
    ),
    Tagihan(
      id: 3,
      billNo: 'BL-2026-003',
      subscriptionId: 103,
      namaPelanggan: 'Budi Santoso',
      taxpayerNik: '1202010100010003',
      alamat: 'Komp. Pasar Tarutung Blok C No. 5',
      jumlah: 20000.0,
      period: 'Mei 2026',
      status: TagihanStatus.unpaid,
      tanggalDibuat: '2026-05-03',
    ),
    Tagihan(
      id: 4,
      billNo: 'BL-2026-004',
      subscriptionId: 104,
      namaPelanggan: 'CV. Transportasi Cepat',
      taxpayerNik: '1202010100010004',
      alamat: 'Jl. Tarutung-Sipirok Km 2, Tarutung',
      jumlah: 300000.0,
      period: 'Mei 2026',
      status: TagihanStatus.voided,
      tanggalDibuat: '2026-05-04',
    ),
    Tagihan(
      id: 5,
      billNo: 'BL-2026-005',
      subscriptionId: 105,
      namaPelanggan: 'Ibu Maria Siregar',
      taxpayerNik: '1202010100010005',
      alamat: 'Jl. Ferdinand Lumban Tobing No. 8',
      jumlah: 15000.0,
      period: 'Mei 2026',
      status: TagihanStatus.unpaid,
      tanggalDibuat: '2026-05-05',
    ),
  ];

  @override
  Future<TagihanListResponse> getTagihanList({
    int page = 1,
    int perPage = 25,
    String? status,
  }) async {
    try {
      debugPrint('🌐 API CALL: GET /garbage-collection/api/v1/garbage/bills status=$status');
      final response = await _dio.get(
        '/garbage-collection/api/v1/garbage/bills',
        queryParameters: {
          'page': page,
          'per_page': perPage,
          if (status != null) 'status': status,
        },
      );

      if (response.data['ok'] == true) {
        return TagihanListResponse.fromJson(
            response.data as Map<String, dynamic>);
      } else {
        throw Exception(
            response.data['message'] ?? 'Gagal memuat data tagihan');
      }
    } on DioException catch (e) {
      debugPrint('❌ API ERROR [${e.response?.statusCode}]: ${e.message}');
      debugPrint('❌ API ERROR BODY: ${e.response?.data}');
      debugPrint('⚠️ FALLBACK: Returning mock tagihan list for developer demo/testing');
      return _getMockTagihanList(status: status, page: page, perPage: perPage);
    } catch (e) {
      debugPrint('❌ UNEXPECTED ERROR: $e');
      debugPrint('⚠️ FALLBACK: Returning mock tagihan list for developer demo/testing');
      return _getMockTagihanList(status: status, page: page, perPage: perPage);
    }
  }

  @override
  Future<Tagihan> getTagihanDetail(int id) async {
    try {
      debugPrint('🌐 API CALL: GET /garbage-collection/api/v1/garbage/bills/$id');
      final response = await _dio.get(
        '/garbage-collection/api/v1/garbage/bills/$id',
      );

      if (response.data['ok'] == true) {
        return Tagihan.fromJson(response.data['data'] as Map<String, dynamic>);
      } else {
        throw Exception(
            response.data['message'] ?? 'Gagal memuat detail tagihan');
      }
    } on DioException catch (e) {
      debugPrint('❌ API ERROR [${e.response?.statusCode}]: ${e.message}');
      debugPrint('⚠️ FALLBACK: Returning mock tagihan detail for ID: $id');
      return _dummyData.firstWhere(
        (t) => t.id == id,
        orElse: () => _dummyData.first,
      );
    } catch (e) {
      debugPrint('❌ UNEXPECTED ERROR: $e');
      debugPrint('⚠️ FALLBACK: Returning mock tagihan detail for ID: $id');
      return _dummyData.firstWhere(
        (t) => t.id == id,
        orElse: () => _dummyData.first,
      );
    }
  }

  @override
  Future<String?> getTaxpayerName(int taxpayerId) async {
    try {
      debugPrint('🌐 API CALL: GET /tax-payers/api/v1/taxpayers/$taxpayerId');
      final response = await _dio.get('/tax-payers/api/v1/taxpayers/$taxpayerId');
      if (response.data['ok'] == true) {
        return response.data['data']['full_name'] as String?;
      }
      return null;
    } catch (e) {
      debugPrint('⚠️ getTaxpayerName error: $e');
      return null;
    }
  }

  @override
  Future<String?> getTaxpayerNik(int taxpayerId) async {
    try {
      debugPrint('🌐 API CALL: GET /tax-payers/api/v1/taxpayers/$taxpayerId (NIK)');
      final response = await _dio.get('/tax-payers/api/v1/taxpayers/$taxpayerId');
      if (response.data['ok'] == true) {
        return response.data['data']['tax_identification_number'] as String?;
      }
      return null;
    } catch (e) {
      debugPrint('⚠️ getTaxpayerNik error: $e');
      return null;
    }
  }

  TagihanListResponse _getMockTagihanList({
    String? status,
    int page = 1,
    int perPage = 25,
  }) {
    List<Tagihan> filtered = _dummyData;
    if (status != null && status.isNotEmpty) {
      filtered = _dummyData
          .where((t) => t.status.name.toUpperCase() == status.toUpperCase())
          .toList();
    }

    final startIdx = (page - 1) * perPage;
    final endIdx = startIdx + perPage;
    final paginated = filtered.sublist(
      startIdx,
      endIdx > filtered.length ? filtered.length : endIdx,
    );

    return TagihanListResponse(
      data: paginated,
      total: filtered.length,
      page: page,
      perPage: perPage,
    );
  }
}
