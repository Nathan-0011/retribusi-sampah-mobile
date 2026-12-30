/// SCAN STATE - State classes untuk scanning workflow

import 'package:equatable/equatable.dart';

import '../models/billing_data.dart';
import '../models/scan_result.dart';

abstract class ScanState extends Equatable {
  const ScanState();

  @override
  List<Object?> get props => [];
}

// ─── SCAN STATES ──────────────────────────────────────────────────────────

/// Initial state
class ScanInitial extends ScanState {
  const ScanInitial();
}

/// Camera sedang inisialisasi
class ScanCameraInitializing extends ScanState {
  const ScanCameraInitializing();
}

/// Camera ready untuk scan
class ScanCameraReady extends ScanState {
  const ScanCameraReady({this.isFlashOn = false});

  final bool isFlashOn;

  @override
  List<Object?> get props => [isFlashOn];
}

/// Scanning in progress
class ScanProcessing extends ScanState {
  const ScanProcessing();
}

/// Scan berhasil - QR code terdeteksi
class ScanSuccess extends ScanState {
  const ScanSuccess({
    required this.scanResult,
    required this.billing,
  });

  final ScanResult scanResult;
  final BillingData billing;

  @override
  List<Object?> get props => [scanResult, billing];
}

/// Scan gagal
class ScanFailure extends ScanState {
  const ScanFailure({
    required this.message,
    this.retryable = true,
  });

  final String message;
  final bool retryable;

  @override
  List<Object?> get props => [message, retryable];
}

// ─── PAYMENT CONFIRMATION STATES ───────────────────────────────────────────

/// Menampilkan detail pembayaran
class PaymentDetailLoaded extends ScanState {
  const PaymentDetailLoaded({
    required this.billing,
    required this.selectedMethod,
  });

  final BillingData billing;
  final String? selectedMethod;

  @override
  List<Object?> get props => [billing, selectedMethod];
}

/// Payment sedang diproses
class PaymentProcessing extends ScanState {
  const PaymentProcessing({required this.billing});

  final BillingData billing;

  @override
  List<Object?> get props => [billing];
}

/// Payment berhasil
class PaymentSuccess extends ScanState {
  const PaymentSuccess({
    required this.billing,
    required this.paymentId,
    required this.message,
  });

  final BillingData billing;
  final String paymentId;
  final String message;

  @override
  List<Object?> get props => [billing, paymentId, message];
}

/// Payment gagal
class PaymentFailure extends ScanState {
  const PaymentFailure({required this.message});

  final String message;

  @override
  List<Object?> get props => [message];
}
