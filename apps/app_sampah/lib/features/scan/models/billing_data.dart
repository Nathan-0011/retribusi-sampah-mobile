/// PAYMENT MODEL - Data detail pembayaran pelanggan
///
/// Struktur:
/// - billId, customerId, amount, period, status
/// - payment methods
/// - payment history

import 'package:equatable/equatable.dart';

enum PaymentStatus {
  belumBayar(0xFFE53935, 'Belum Bayar'),
  sebagianBayar(0xFFFFA500, 'Sebagian Bayar'),
  lunas(0xFF00B14F, 'Lunas');

  const PaymentStatus(this.colorValue, this.label);
  final int colorValue;
  final String label;
}

enum PaymentMethod {
  tunai('Tunai'),
  transfer('Transfer'),
  qris('QRIS');

  const PaymentMethod(this.label);
  final String label;
}

class BillingData extends Equatable {
  const BillingData({
    required this.billId,
    required this.customerId,
    required this.customerName,
    required this.address,
    required this.phoneNumber,
    required this.subscriptionNumber,
    required this.billingPeriod,
    required this.amount,
    required this.status,
    required this.dueDate,
    this.paymentHistory = const [],
    this.notes = '',
  });

  /// ID Tagihan
  final String billId;

  /// ID Pelanggan
  final String customerId;

  /// Nama pelanggan
  final String customerName;

  /// Alamat
  final String address;

  /// Nomor telepon
  final String phoneNumber;

  /// Nomor langganan
  final String subscriptionNumber;

  /// Periode tagihan (e.g., "April 2026")
  final String billingPeriod;

  /// Total tagihan
  final double amount;

  /// Status pembayaran
  final PaymentStatus status;

  /// Tanggal jatuh tempo
  final DateTime dueDate;

  /// Riwayat pembayaran
  final List<PaymentHistory> paymentHistory;

  /// Catatan tambahan
  final String notes;

  /// Check if overdue
  bool get isOverdue => DateTime.now().isAfter(dueDate);

  /// Check if fully paid
  bool get isPaid => status == PaymentStatus.lunas;

  @override
  List<Object?> get props => [
        billId,
        customerId,
        customerName,
        address,
        phoneNumber,
        subscriptionNumber,
        billingPeriod,
        amount,
        status,
        dueDate,
        paymentHistory,
        notes,
      ];

  BillingData copyWith({
    String? billId,
    String? customerId,
    String? customerName,
    String? address,
    String? phoneNumber,
    String? subscriptionNumber,
    String? billingPeriod,
    double? amount,
    PaymentStatus? status,
    DateTime? dueDate,
    List<PaymentHistory>? paymentHistory,
    String? notes,
  }) =>
      BillingData(
        billId: billId ?? this.billId,
        customerId: customerId ?? this.customerId,
        customerName: customerName ?? this.customerName,
        address: address ?? this.address,
        phoneNumber: phoneNumber ?? this.phoneNumber,
        subscriptionNumber: subscriptionNumber ?? this.subscriptionNumber,
        billingPeriod: billingPeriod ?? this.billingPeriod,
        amount: amount ?? this.amount,
        status: status ?? this.status,
        dueDate: dueDate ?? this.dueDate,
        paymentHistory: paymentHistory ?? this.paymentHistory,
        notes: notes ?? this.notes,
      );
}

/// Riwayat Pembayaran
class PaymentHistory extends Equatable {
  const PaymentHistory({
    required this.paymentId,
    required this.date,
    required this.amount,
    required this.method,
    required this.verifiedBy,
    required this.notes,
  });

  /// ID Pembayaran
  final String paymentId;

  /// Tanggal pembayaran
  final DateTime date;

  /// Jumlah pembayaran
  final double amount;

  /// Metode pembayaran
  final String method;

  /// Diverifikasi oleh (nama petugas)
  final String verifiedBy;

  /// Catatan
  final String notes;

  @override
  List<Object?> get props =>
      [paymentId, date, amount, method, verifiedBy, notes];
}

/// Konfirmasi Pembayaran - Request ke backend
class PaymentConfirmation extends Equatable {
  const PaymentConfirmation({
    required this.billId,
    required this.customerId,
    required this.amount,
    required this.method,
    required this.officerId,
    required this.timestamp,
    this.notes = '',
    this.referenceNumber = '',
  });

  /// ID Tagihan
  final String billId;

  /// ID Pelanggan
  final String customerId;

  /// Jumlah pembayaran
  final double amount;

  /// Metode pembayaran
  final String method;

  /// ID Petugas (dari user login)
  final String officerId;

  /// Timestamp konfirmasi
  final DateTime timestamp;

  /// Catatan tambahan
  final String notes;

  /// Nomor referensi (untuk transfer/QRIS)
  final String referenceNumber;

  @override
  List<Object?> get props => [
        billId,
        customerId,
        amount,
        method,
        officerId,
        timestamp,
        notes,
        referenceNumber,
      ];

  /// Convert ke JSON untuk API request
  Map<String, dynamic> toJson() => {
        'bill_id': billId,
        'customer_id': customerId,
        'amount': amount,
        'payment_method': method,
        'officer_id': officerId,
        'timestamp': timestamp.toIso8601String(),
        'notes': notes,
        'reference_number': referenceNumber,
      };
}
