import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';

/// Model untuk Permohonan Penempatan Pelataran (PKL)
///
/// Source GET  : /traditional/api/v1/traditional/pkl-registrations/taxpayer/{id}/history
/// Source POST : /traditional/api/v1/traditional/pkl-registrations
class PklRegistrationModel {
  const PklRegistrationModel({
    required this.id,
    required this.taxpayerId,
    required this.taxpayerNik,
    required this.taxpayerName,
    required this.marketId,
    required this.status,
    this.pklCode,
    this.marketCode,
    this.marketName,
    this.stallTariffId,
    this.tariffLabel,
    this.tariffAmount,
    this.billingPeriod,
    this.businessDescription,
    this.zone,
    this.stallId,
    this.notes,
    this.startedAt,
    this.endedAt,
    this.approvedAt,
    this.approvedBy,
    this.createdBy,
    this.createdAt,
    this.updatedAt,
  });

  final int id;
  final int taxpayerId;
  final String taxpayerNik;
  final String taxpayerName;
  final int marketId;
  final String status;
  final String? pklCode;
  final String? marketCode;
  final String? marketName;
  final int? stallTariffId;
  final String? tariffLabel;
  final int? tariffAmount;
  final String? billingPeriod;
  final String? businessDescription;
  final String? zone;
  final int? stallId;
  final String? notes;
  final String? startedAt;
  final String? endedAt;
  final String? approvedAt;
  final String? approvedBy;
  final String? createdBy;
  final String? createdAt;
  final String? updatedAt;

  factory PklRegistrationModel.fromJson(Map<String, dynamic> json) {
    return PklRegistrationModel(
      id: (json['id'] as num).toInt(),
      taxpayerId: (json['taxpayer_id'] as num?)?.toInt() ?? 0,
      taxpayerNik: json['taxpayer_nik'] as String? ?? '',
      taxpayerName: json['taxpayer_name'] as String? ?? '',
      marketId: (json['market_id'] as num?)?.toInt() ?? 0,
      status: json['status'] as String? ?? 'pending',
      pklCode: json['pkl_code'] as String?,
      marketCode: json['market_code'] as String?,
      marketName: json['market_name'] as String?,
      stallTariffId: (json['stall_tariff_id'] as num?)?.toInt(),
      tariffLabel: json['tariff_label'] as String?,
      tariffAmount: (json['tariff_amount'] as num?)?.toInt(),
      billingPeriod: json['billing_period'] as String?,
      businessDescription: json['business_description'] as String?,
      zone: json['zone'] as String?,
      stallId: (json['stall_id'] as num?)?.toInt(),
      notes: json['notes'] as String?,
      startedAt: json['started_at'] as String?,
      endedAt: json['ended_at'] as String?,
      approvedAt: json['approved_at'] as String?,
      approvedBy: json['approved_by'] as String?,
      createdBy: json['created_by'] as String?,
      createdAt: json['created_at'] as String?,
      updatedAt: json['updated_at'] as String?,
    );
  }

  // ── Computed getters ──────────────────────────────────────────────────────

  String get statusLabel => switch (status.toLowerCase()) {
        'pending' || 'submitted' || 'diajukan' => 'Diajukan',
        'approved' || 'disetujui' => 'Disetujui',
        'rejected' || 'ditolak' => 'Ditolak',
        'cancelled' || 'dibatalkan' => 'Dibatalkan',
        'active' || 'aktif' => 'Aktif',
        'ended' || 'selesai' => 'Selesai',
        _ => status,
      };

  Color get statusColor => switch (status.toLowerCase()) {
        'approved' || 'active' || 'disetujui' || 'aktif' => RetribusiColors.lunas,
        'pending' || 'submitted' || 'diajukan' => RetribusiColors.jatuhTempo,
        'rejected' || 'cancelled' || 'ended' ||
        'ditolak' || 'dibatalkan' || 'selesai' => Colors.grey,
        _ => RetribusiColors.belumLunas,
      };

  bool get isActive =>
      status.toLowerCase() == 'approved' ||
      status.toLowerCase() == 'active' ||
      status.toLowerCase() == 'aktif' ||
      status.toLowerCase() == 'disetujui';

  bool get isPending =>
      status.toLowerCase() == 'pending' ||
      status.toLowerCase() == 'submitted' ||
      status.toLowerCase() == 'diajukan';

  bool get isTerminal =>
      status.toLowerCase() == 'rejected' ||
      status.toLowerCase() == 'cancelled' ||
      status.toLowerCase() == 'ended' ||
      status.toLowerCase() == 'ditolak' ||
      status.toLowerCase() == 'dibatalkan' ||
      status.toLowerCase() == 'selesai';

  String get displayName => marketName ?? 'Pasar #$marketId';

  String get displayCode => pklCode ?? 'PKL #$id';

  String get createdAtLabel {
    if (createdAt == null) return '-';
    try {
      final dt = DateTime.parse(createdAt!).toLocal();
      return '${dt.day.toString().padLeft(2, '0')}/${dt.month.toString().padLeft(2, '0')}/${dt.year}';
    } catch (_) {
      return createdAt!;
    }
  }

  String get approvedAtLabel {
    if (approvedAt == null) return '-';
    try {
      final dt = DateTime.parse(approvedAt!).toLocal();
      return '${dt.day.toString().padLeft(2, '0')}/${dt.month.toString().padLeft(2, '0')}/${dt.year}';
    } catch (_) {
      return approvedAt!;
    }
  }
}
