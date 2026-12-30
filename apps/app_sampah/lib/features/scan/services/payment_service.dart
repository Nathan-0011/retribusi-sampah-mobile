/// PAYMENT SERVICE - Handle payment operations
///
/// Service untuk fetch billing data dan submit payment confirmations



import '../models/billing_data.dart';
import '../models/scan_result.dart';

abstract class PaymentService {
  /// Fetch detail tagihan berdasarkan scan result
  Future<BillingData> getBillingDetails(ScanResult scanResult);

  /// Submit payment confirmation ke backend
  Future<PaymentConfirmationResponse> confirmPayment(
    PaymentConfirmation confirmation,
  );
}

class PaymentConfirmationResponse {
  PaymentConfirmationResponse({
    required this.success,
    required this.message,
    required this.paymentId,
    this.newStatus = PaymentStatus.lunas,
  });

  final bool success;
  final String message;
  final String paymentId;
  final PaymentStatus newStatus;
}

/// Mock implementation - returns test data
class MockPaymentService implements PaymentService {
  @override
  Future<BillingData> getBillingDetails(ScanResult scanResult) async {
    // Simulate network delay
    await Future.delayed(const Duration(milliseconds: 800));

    // Mock data berdasarkan customer ID
    final mockData = {
      'CUST-001': BillingData(
        billId: 'INV-2026-0001',
        customerId: 'CUST-001',
        customerName: 'Budi Santoso',
        address: 'Jl. Merdeka No. 12, Sipabolon',
        phoneNumber: '081234567890',
        subscriptionNumber: 'SUBS-001-2026',
        billingPeriod: 'April 2026',
        amount: 25000,
        status: PaymentStatus.belumBayar,
        dueDate: DateTime(2026, 4, 30),
        paymentHistory: [
          PaymentHistory(
            paymentId: 'PAY-001',
            date: DateTime(2026, 3, 15),
            amount: 25000,
            method: 'Tunai',
            verifiedBy: 'Roni Petugas',
            notes: 'Pembayaran maret',
          ),
        ],
      ),
      'CUST-002': BillingData(
        billId: 'INV-2026-0002',
        customerId: 'CUST-002',
        customerName: 'Sari Dewi',
        address: 'Jl. Pahlawan No. 5, Aek Libung',
        phoneNumber: '082345678901',
        subscriptionNumber: 'SUBS-002-2026',
        billingPeriod: 'April 2026',
        amount: 30000,
        status: PaymentStatus.sebagianBayar,
        dueDate: DateTime(2026, 4, 25),
        paymentHistory: [
          PaymentHistory(
            paymentId: 'PAY-002',
            date: DateTime(2026, 2, 10),
            amount: 15000,
            method: 'Transfer',
            verifiedBy: 'Admin Sys',
            notes: 'DP Febuari',
          ),
        ],
      ),
      'CUST-003': BillingData(
        billId: 'INV-2026-0003',
        customerId: 'CUST-003',
        customerName: 'Ahmad Fauzi',
        address: 'Jl. Sudirman No. 88, Pematangsiantar',
        phoneNumber: '083456789012',
        subscriptionNumber: 'SUBS-003-2026',
        billingPeriod: 'April 2026',
        amount: 20000,
        status: PaymentStatus.lunas,
        dueDate: DateTime(2026, 4, 15),
        paymentHistory: [
          PaymentHistory(
            paymentId: 'PAY-003',
            date: DateTime(2026, 4, 10),
            amount: 20000,
            method: 'QRIS',
            verifiedBy: 'Petugas Mobile',
            notes: 'Pembayaran via QRIS',
          ),
        ],
      ),
    };

    final billing = mockData[scanResult.customerId];
    if (billing != null) {
      return billing;
    }

    // Fallback: customer tidak ditemukan
    throw Exception(
      'Data pelanggan dengan ID ${scanResult.customerId} tidak ditemukan',
    );
  }

  @override
  Future<PaymentConfirmationResponse> confirmPayment(
    PaymentConfirmation confirmation,
  ) async {
    // Simulate network delay
    await Future.delayed(const Duration(milliseconds: 1200));

    // Mock success response
    return PaymentConfirmationResponse(
      success: true,
      message: 'Pembayaran berhasil dikonfirmasi',
      paymentId: 'PAY-${DateTime.now().millisecondsSinceEpoch}',
      newStatus: PaymentStatus.lunas,
    );
  }
}
