import 'dart:io';
import 'package:dio/dio.dart';

import 'i_bukti_pembayaran_repository.dart';

class BuktiPembayaranRepository implements IBuktiPembayaranRepository {
  BuktiPembayaranRepository({required this.apiClient});

  final Dio apiClient;

  @override
  Future<String> uploadBukti({
    required String tagihanId,
    required String filePath,
    required String fileName,
  }) async {
    try {
      // Create multipart form data
      final formData = FormData.fromMap({
        'tagihan_id': tagihanId,
        'bukti': await MultipartFile.fromFile(
          filePath,
          filename: fileName,
        ),
        'upload_timestamp': DateTime.now().toIso8601String(),
      });

      // Upload ke endpoint
      final response = await apiClient.post(
        '/garbage-collection/api/v1/mobile/garbage/bills/$tagihanId/upload-bukti',
        data: formData,
      );

      if (response.data['ok'] == true) {
        return (response.data['data']['upload_id'] ?? '') as String;
      }

      throw Exception(
        response.data['message'] ?? 'Gagal upload bukti pembayaran',
      );
    } on DioException catch (e) {
      throw Exception(
        e.response?.data['message'] ?? e.message ?? 'Upload gagal',
      );
    } catch (e) {
      throw Exception('Upload bukti gagal: ${e.toString()}');
    }
  }
}
