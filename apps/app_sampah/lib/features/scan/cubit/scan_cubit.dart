/// SCAN CUBIT - Business logic untuk scan dan payment workflow

import 'package:flutter_bloc/flutter_bloc.dart';

import '../models/billing_data.dart';
import '../models/scan_result.dart';
import '../services/payment_service.dart';
import '../services/scan_service.dart';
import 'scan_state.dart';

class ScanCubit extends Cubit<ScanState> {
  ScanCubit({
    required this.scanService,
    required this.paymentService,
  }) : super(const ScanInitial());

  final ScanService scanService;
  final PaymentService paymentService;

  /// Initialize camera
  Future<void> initializeCamera() async {
    emit(const ScanCameraInitializing());

    // Simulate camera init delay
    await Future.delayed(const Duration(milliseconds: 500));

    emit(const ScanCameraReady(isFlashOn: false));
  }

  /// Toggle flash on/off
  void toggleFlash() {
    final currentState = state;
    if (currentState is ScanCameraReady) {
      emit(ScanCameraReady(isFlashOn: !currentState.isFlashOn));
    }
  }

  /// Process scanned QR code untuk Payment
  Future<void> processQRCode(String qrData) async {
    emit(const ScanProcessing());

    try {
      final scanResult = await scanService.validateQRCode(qrData);

      // Fetch billing details
      final billing = await paymentService.getBillingDetails(scanResult);

      // Success - move to payment detail view
      emit(ScanSuccess(
        scanResult: scanResult,
        billing: billing,
      ));
    } catch (e) {
      emit(ScanFailure(
        message: e.toString(),
        retryable: true,
      ));
    }
  }

  /// Load payment detail
  Future<void> loadPaymentDetail(BillingData billing) async {
    emit(PaymentDetailLoaded(
      billing: billing,
      selectedMethod: null,
    ));
  }

  /// Select payment method
  void selectPaymentMethod(String method) {
    final currentState = state;
    if (currentState is PaymentDetailLoaded) {
      emit(PaymentDetailLoaded(
        billing: currentState.billing,
        selectedMethod: method,
      ));
    }
  }

  /// Confirm payment
  Future<void> confirmPayment({
    required BillingData billing,
    required String paymentMethod,
    required String officerId,
    String notes = '',
    String referenceNumber = '',
  }) async {
    emit(PaymentProcessing(billing: billing));

    try {
      // Create confirmation request
      final confirmation = PaymentConfirmation(
        billId: billing.billId,
        customerId: billing.customerId,
        amount: billing.amount,
        method: paymentMethod,
        officerId: officerId,
        timestamp: DateTime.now(),
        notes: notes,
        referenceNumber: referenceNumber,
      );

      // Submit to backend
      final response = await paymentService.confirmPayment(confirmation);

      if (response.success) {
        emit(PaymentSuccess(
          billing: billing.copyWith(status: response.newStatus),
          paymentId: response.paymentId,
          message: response.message,
        ));
      } else {
        emit(PaymentFailure(message: response.message));
      }
    } catch (e) {
      emit(PaymentFailure(message: 'Gagal konfirmasi pembayaran: $e'));
    }
  }

  /// Reset ke scan screen
  void resetToScan() {
    emit(const ScanCameraReady(isFlashOn: false));
  }

  /// Try scan again
  void retryScan() {
    emit(const ScanCameraReady(isFlashOn: false));
  }

  /// Manual input customer ID untuk cari Tagihan
  Future<void> manualInputCustomerId(String customerId) async {
    try {
      // Proses sebagai pencarian Tagihan
      final scanResult = ScanResult(
        scanId: DateTime.now().millisecondsSinceEpoch.toString(),
        customerId: customerId,
        billId: '',
        rawData: customerId,
        timestamp: DateTime.now(),
      );

      // Fetch billing details
      final billing = await paymentService.getBillingDetails(scanResult);

      emit(ScanSuccess(
        scanResult: scanResult,
        billing: billing,
      ));
    } catch (e) {
      emit(ScanFailure(
        message: e.toString(),
        retryable: true,
      ));
    }
  }
}
