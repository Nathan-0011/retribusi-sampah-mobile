import 'dart:async';
import 'package:intl/intl.dart';

import 'i_pembayaran_repository.dart';
import 'pembayaran_model.dart';

/// Mock Pembayaran Repository untuk development
/// Menyediakan instant validation tanpa perlu backend
class MockPembayaranRepository implements IPembayaranRepository {
  @override
  Future<PaymentValidationResponse> validateCashPayment({
    required String tagihanId,
    required double amount,
    required String paymentMethod,
  }) async {
    // Simulate network delay
    await Future.delayed(const Duration(milliseconds: 800));

    // Generate reference number
    final now = DateTime.now();
    final formatter = DateFormat('yyyyMMdd-HHmmss');
    final timestamp = formatter.format(now);
    final refNumber = 'RF-$timestamp-$tagihanId';

    print(
      '🟡 [MockPembayaranRepository] ✅ Validasi pembayaran BERHASIL\n'
      '   - Tagihan ID: $tagihanId\n'
      '   - Amount: Rp $amount\n'
      '   - Method: $paymentMethod\n'
      '   - Reference: $refNumber',
    );

    // Return success response
    return PaymentValidationResponse(
      referenceNumber: refNumber,
      amount: amount,
      paymentMethod: paymentMethod,
      status: 'completed',
      message: '✅ Pembayaran tunai BERHASIL divalidasi oleh Petugas',
    );
  }
}
