/// SCAN RESULT MODEL - Data dari QR Code yang berhasil di-scan
///
/// Struktur:
/// - scanId: unique identifier hasil scan
/// - customerId: id pelanggan dari QR
/// - billId: id tagihan
/// - timestamp: waktu scan

import 'package:equatable/equatable.dart';

class ScanResult extends Equatable {
  const ScanResult({
    required this.scanId,
    required this.customerId,
    required this.billId,
    required this.rawData,
    required this.timestamp,
  });

  /// Parse QR code data format: "BILL:customerId:billId"
  /// atau custom format sesuai backend
  factory ScanResult.fromQRCode(String qrData) {
    final parts = qrData.split(':');

    // Simple format: BILL:12345:INV-2026-001
    // atau custom format bisa disesuaikan
    if (parts.length >= 3 && parts[0] == 'BILL') {
      return ScanResult(
        scanId: DateTime.now().millisecondsSinceEpoch.toString(),
        customerId: parts[1],
        billId: parts[2],
        rawData: qrData,
        timestamp: DateTime.now(),
      );
    }

    // Fallback: assume qrData is customerId only
    return ScanResult(
      scanId: DateTime.now().millisecondsSinceEpoch.toString(),
      customerId: qrData,
      billId: '',
      rawData: qrData,
      timestamp: DateTime.now(),
    );
  }

  /// Unique scan session ID
  final String scanId;

  /// ID Pelanggan (dari QR code)
  final String customerId;

  /// ID Tagihan/Bill (dari QR code)
  final String billId;

  /// Raw data dari QR code
  final String rawData;

  /// Timestamp scan
  final DateTime timestamp;

  @override
  List<Object?> get props => [scanId, customerId, billId, rawData, timestamp];

  ScanResult copyWith({
    String? scanId,
    String? customerId,
    String? billId,
    String? rawData,
    DateTime? timestamp,
  }) =>
      ScanResult(
        scanId: scanId ?? this.scanId,
        customerId: customerId ?? this.customerId,
        billId: billId ?? this.billId,
        rawData: rawData ?? this.rawData,
        timestamp: timestamp ?? this.timestamp,
      );
}
