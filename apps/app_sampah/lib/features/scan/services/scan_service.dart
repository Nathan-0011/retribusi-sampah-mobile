/// SCAN SERVICE - Handle QR code scanning logic
///
/// Interfaces untuk camera scanning dan data processing

import 'dart:async';

import '../models/scan_result.dart';

abstract class ScanService {
  /// Validasi QR code data
  /// Return ScanResult jika valid, throw exception jika invalid
  Future<ScanResult> validateQRCode(String qrData);

  /// Simulate scan dengan delay (untuk testing)
  Future<void> simulateScanDelay();
}

/// Mock implementation - untuk development sebelum real QR code plugin
class MockScanService implements ScanService {
  @override
  Future<ScanResult> validateQRCode(String qrData) async {
    // Simulate network delay
    await simulateScanDelay();

    // Validate format: must start with BILL: atau just ID
    if (qrData.isEmpty) {
      throw Exception('QR Code tidak valid - data kosong');
    }

    // Try parse dengan format BILL:customerId:billId
    if (qrData.startsWith('BILL:')) {
      final parts = qrData.split(':');
      if (parts.length >= 3) {
        return ScanResult.fromQRCode(qrData);
      }
    }

    // Allow raw ID scans too
    if (qrData.length >= 5) {
      return ScanResult.fromQRCode(qrData);
    }

    throw Exception(
      'Format QR Code tidak dikenali. Gunakan format: BILL:customerId:billId',
    );
  }

  @override
  Future<void> simulateScanDelay() async {
    await Future.delayed(const Duration(milliseconds: 500));
  }
}

// ─── Mock Data untuk testing ───────────────────────────────────────────────

// Sample valid QR codes untuk testing
const mockQRCodes = [
  'BILL:CUST-001:INV-2026-0001',
  'BILL:CUST-002:INV-2026-0002',
  'BILL:CUST-003:INV-2026-0003',
];
