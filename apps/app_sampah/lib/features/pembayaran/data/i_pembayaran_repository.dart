import 'pembayaran_model.dart';

/// Interface untuk Pembayaran Repository
/// Memungkinkan switching antara real API dan mock data tanpa mengubah UI layer
abstract class IPembayaranRepository {
  /// Validate cash payment untuk tagihan
  Future<PaymentValidationResponse> validateCashPayment({
    required String tagihanId,
    required double amount,
    required String paymentMethod,
  });
}
