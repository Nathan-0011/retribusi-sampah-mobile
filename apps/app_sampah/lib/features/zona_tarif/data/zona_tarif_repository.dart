import 'package:core_network/core_network.dart';
import 'package:dio/dio.dart';

import 'i_zona_tarif_repository.dart';
import 'zona_tarif_model.dart';

class ZonaTarifRepository implements IZonaTarifRepository {
  const ZonaTarifRepository({required Dio dio}) : _dio = dio;

  final Dio _dio;

  // Daftar endpoint yang mungkin tersedia pada backend.
  // Kami mencoba urutan ini sampai salah satu berhasil (status 200).
  static const List<String> _endpoints = [
    '/garbage-collection/api/v1/garbage/tariff-zones', // versi lama / yang diharapkan
    '/garbage-collection/api/v1/garbage/tariffs', // alternatif umum
    '/garbage-collection/api/v1/garbage/zone-tariffs', // kemungkinan penamaan lain
  ];

  @override
  Future<List<ZonaTarif>> getZonaTarif() async {
    // Try each possible endpoint until one succeeds
    for (final ep in _endpoints) {
      try {
        final response = await _dio.get(
          ep,
          options: Options(
            headers: {'X-Tenant-Id': AppConfig.tenantId},
          ),
        );

        if (response.data['ok'] == true) {
          final data = response.data['data'];
          if (data is List) {
            return data
                .cast<Map<String, dynamic>>()
                .map(ZonaTarif.fromJson)
                .toList();
          }
          return [];
        } else {
          // Jika respons bukan ok, coba endpoint lain
          continue;
        }
      } on DioException catch (_) {
        // Kesalahan jaringan atau status non‑200, lanjut ke endpoint berikutnya
        continue;
      } catch (_) {
        // Kesalahan tak terduga, lanjut ke endpoint berikutnya
        continue;
      }
    }
    // Semua endpoint gagal
    throw Exception(
        'Tidak dapat memuat zona tarif dari semua endpoint yang tersedia');
  }
}
