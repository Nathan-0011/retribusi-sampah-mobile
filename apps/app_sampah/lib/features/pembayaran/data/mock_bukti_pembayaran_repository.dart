import 'dart:async';
import 'package:intl/intl.dart';

import 'i_bukti_pembayaran_repository.dart';

/// Mock Bukti Pembayaran Repository untuk development
/// Menyediakan instant upload tanpa perlu backend
class MockBuktiPembayaranRepository implements IBuktiPembayaranRepository {
  @override
  Future<String> uploadBukti({
    required String tagihanId,
    required String filePath,
    required String fileName,
  }) async {
    // Simulate upload delay (500-1500ms)
    await Future.delayed(
      const Duration(milliseconds: 1000),
    );

    // Generate upload reference
    final now = DateTime.now();
    final formatter = DateFormat('yyyyMMdd-HHmmss');
    final timestamp = formatter.format(now);
    final uploadId = 'BUKTI-$timestamp-$tagihanId';

    print(
      '🟡 [MockBuktiPembayaranRepository] ✅ Upload bukti BERHASIL\n'
      '   - Tagihan ID: $tagihanId\n'
      '   - File: $fileName\n'
      '   - Upload ID: $uploadId',
    );

    return uploadId;
  }
}
