/// PEMBAYARAN MODEL

import 'package:equatable/equatable.dart';

class PaymentValidationResponse extends Equatable {
  const PaymentValidationResponse({
    required this.referenceNumber,
    required this.amount,
    required this.paymentMethod,
    required this.status,
    required this.message,
  });

  factory PaymentValidationResponse.fromJson(Map<String, dynamic> json) =>
      PaymentValidationResponse(
        referenceNumber:
            (json['reference_number'] ?? json['id'] ?? '') as String,
        amount: ((json['amount'] ?? 0) as num).toDouble(),
        paymentMethod: (json['payment_method'] ?? 'cash') as String,
        status: (json['status'] ?? 'completed') as String,
        message:
            (json['message'] ?? 'Pembayaran berhasil divalidasi') as String,
      );

  final String referenceNumber;
  final double amount;
  final String paymentMethod;
  final String status; // 'completed', 'pending', 'failed'
  final String message;

  @override
  List<Object?> get props =>
      [referenceNumber, amount, paymentMethod, status, message];
}
