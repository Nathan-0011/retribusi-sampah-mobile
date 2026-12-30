import 'package:dio/dio.dart';

class PaymentRepository {
  final Dio _dio;

  PaymentRepository(this._dio);

  /// Lakukan pembayaran
  Future<Map<String, dynamic>> submitPayment({
    required String billId,
    required double amount,
    required String paymentMethod,
  }) async {
    try {
      final response = await _dio.post('/payments/api/pay', data: {
        'billId': billId,
        'amount': amount,
        'method': paymentMethod,
      });
      return response.data as Map<String, dynamic>;
    } catch (e) {
      rethrow;
    }
  }

  /// Get metode pembayaran yang tersedia
  Future<List<Map<String, dynamic>>> getPaymentMethods() async {
    try {
      final response = await _dio.get('/payments/api/methods');
      final data = response.data as List;
      return data.cast<Map<String, dynamic>>();
    } catch (e) {
      rethrow;
    }
  }
}
