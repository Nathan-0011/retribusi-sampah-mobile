/// Model & enum untuk langganan retribusi sampah
/// Source: GET /garbage-collection/api/v1/mobile/garbage/subscriptions
library;

import 'package:flutter/material.dart';

enum LanggananSampahStatus {
  active('Aktif', Color(0xFF16A34A)),
  submitted('Menunggu Persetujuan', Color(0xFF2563EB)),
  suspended('Ditangguhkan', Color(0xFFD97706)),
  closed('Ditutup', Color(0xFFDC2626));

  const LanggananSampahStatus(this.label, this.color);

  final String label;
  final Color color;

  static LanggananSampahStatus fromString(String value) => switch (
        value.toUpperCase()
      ) {
        'ACTIVE' => LanggananSampahStatus.active,
        'SUBMITTED' => LanggananSampahStatus.submitted,
        'SUSPENDED' => LanggananSampahStatus.suspended,
        'CLOSED' => LanggananSampahStatus.closed,
        _ => LanggananSampahStatus.submitted,
      };

  IconData get icon => switch (this) {
        LanggananSampahStatus.active => Icons.check_circle_rounded,
        LanggananSampahStatus.submitted => Icons.hourglass_top_rounded,
        LanggananSampahStatus.suspended => Icons.pause_circle_rounded,
        LanggananSampahStatus.closed => Icons.cancel_rounded,
      };
}

class LanggananSampahModel {
  const LanggananSampahModel({
    required this.id,
    required this.subscriptionNo,
    required this.address,
    required this.tariffCode,
    required this.tariffAmount,
    required this.status,
    this.tariffZoneId,
    this.tariffZoneName,
    this.notes,
    this.unpaidBillsCount = 0,
    this.unpaidAmount = 0,
    this.createdAt,
    this.updatedAt,
  });

  final int id;
  final String subscriptionNo;
  final String address;
  final String tariffCode;
  final double tariffAmount;
  final LanggananSampahStatus status;
  final int? tariffZoneId;
  final String? tariffZoneName;
  final String? notes;
  final int unpaidBillsCount;
  final double unpaidAmount;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  factory LanggananSampahModel.fromJson(Map<String, dynamic> json) {
    // zona bisa nested di field tariff_zone atau flat
    final zone = json['tariff_zone'] as Map<String, dynamic>?;
    return LanggananSampahModel(
      id: (json['id'] as num).toInt(),
      subscriptionNo: json['subscription_no'] as String? ?? '-',
      address: json['address'] as String? ?? '-',
      tariffCode: json['tariff_code'] as String? ??
          zone?['code'] as String? ?? '-',
      tariffAmount:
          double.tryParse(json['tariff_amount']?.toString() ?? '0') ?? 0,
      status: LanggananSampahStatus.fromString(
          json['status'] as String? ?? 'SUBMITTED'),
      tariffZoneId: (json['tariff_zone_id'] as num?)?.toInt() ??
          (zone?['id'] as num?)?.toInt(),
      tariffZoneName: json['tariff_zone_name'] as String? ??
          zone?['name'] as String?,
      notes: json['notes'] as String?,
      unpaidBillsCount:
          (json['unpaid_bills_count'] as num?)?.toInt() ?? 0,
      unpaidAmount:
          (json['unpaid_amount'] as num?)?.toDouble() ?? 0,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'] as String)
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.tryParse(json['updated_at'] as String)
          : null,
    );
  }

  String get formattedTarif {
    final s = tariffAmount
        .toInt()
        .toString()
        .replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+$)'), (m) => '${m[1]}.');
    return 'Rp $s / bulan';
  }

  String _fmtDate(DateTime? dt) {
    if (dt == null) return '-';
    const bulan = [
      '', 'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
      'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'
    ];
    return '${dt.day} ${bulan[dt.month]} ${dt.year}';
  }

  String get formattedCreatedAt => _fmtDate(createdAt);
  String get formattedUpdatedAt => _fmtDate(updatedAt);
}
