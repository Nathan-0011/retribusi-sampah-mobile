import 'package:equatable/equatable.dart';

/// Status langganan retribusi sampah
enum LanggananStatus {
  active('Aktif', 0xFF00B14F),
  submitted('Menunggu Persetujuan', 0xFF2196F3),
  suspended('Ditangguhkan', 0xFFFFA500),
  closed('Ditutup', 0xFFE53935);

  const LanggananStatus(this.label, this.colorValue);

  final String label;
  final int colorValue;

  static LanggananStatus fromString(String value) {
    switch (value.toUpperCase()) {
      case 'ACTIVE':
      case 'AKTIF':
        return LanggananStatus.active;
      case 'SUBMITTED':
      case 'MENUNGGU':
      case 'MENUNGGU PERSETUJUAN':
        return LanggananStatus.submitted;
      case 'SUSPENDED':
      case 'DITANGGUHKAN':
        return LanggananStatus.suspended;
      case 'CLOSED':
      case 'DITUTUP':
        return LanggananStatus.closed;
      default:
        return LanggananStatus.closed;
    }
  }
}

/// Model data langganan retribusi sampah
class LanggananModel extends Equatable {
  const LanggananModel({
    required this.id,
    required this.subscriptionNo,
    required this.taxpayerId,
    required this.address,
    required this.tariffCode,
    required this.tariffAmount,
    required this.status,
    required this.unpaidBillsCount,
    required this.unpaidAmount,
    this.villageId,
    this.tariffZoneId,
    this.notes,
    this.createdAt,
    this.updatedAt,
    this.taxpayerName,
    this.taxpayerNik,
  });

  final int id;
  final String subscriptionNo;
  final int taxpayerId;
  final String address;
  final String tariffCode;
  final double tariffAmount;
  final LanggananStatus status;
  final int unpaidBillsCount;
  final double unpaidAmount;
  final String? villageId;
  final int? tariffZoneId;
  final String? notes;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  /// Enriched from tax-payer-service (may be null before enrichment)
  final String? taxpayerName;
  final String? taxpayerNik;

  factory LanggananModel.fromJson(Map<String, dynamic> json) {
    return LanggananModel(
      id: (json['id'] as num).toInt(),
      subscriptionNo: json['subscription_no'] as String? ?? '',
      taxpayerId: (json['taxpayer_id'] as num?)?.toInt() ?? 0,
      address: json['address'] as String? ?? '',
      tariffCode: json['tariff_code'] as String? ?? '',
      tariffAmount: double.tryParse(json['tariff_amount']?.toString() ?? '0') ?? 0,
      status: LanggananStatus.fromString(json['status'] as String? ?? ''),
      unpaidBillsCount: (json['unpaid_count'] as num?)?.toInt() ?? 0,
      unpaidAmount: (json['unpaid_amount'] as num?)?.toDouble() ?? 0,
      villageId: json['village_id'] as String?,
      tariffZoneId: (json['tariff_zone_id'] as num?)?.toInt(),
      notes: json['notes'] as String?,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'] as String)
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.tryParse(json['updated_at'] as String)
          : null,
    );
  }

  LanggananModel copyWith({
    String? taxpayerName,
    String? taxpayerNik,
  }) {
    return LanggananModel(
      id: id,
      subscriptionNo: subscriptionNo,
      taxpayerId: taxpayerId,
      address: address,
      tariffCode: tariffCode,
      tariffAmount: tariffAmount,
      status: status,
      unpaidBillsCount: unpaidBillsCount,
      unpaidAmount: unpaidAmount,
      villageId: villageId,
      tariffZoneId: tariffZoneId,
      notes: notes,
      createdAt: createdAt,
      updatedAt: updatedAt,
      taxpayerName: taxpayerName ?? this.taxpayerName,
      taxpayerNik: taxpayerNik ?? this.taxpayerNik,
    );
  }

  LanggananModel copyWithAddressAndAmount(String address, double tariffAmount) {
    return LanggananModel(
      id: id,
      subscriptionNo: subscriptionNo,
      taxpayerId: taxpayerId,
      address: address,
      tariffCode: tariffCode,
      tariffAmount: tariffAmount,
      status: status,
      unpaidBillsCount: unpaidBillsCount,
      unpaidAmount: unpaidAmount,
      villageId: villageId,
      tariffZoneId: tariffZoneId,
      notes: notes,
      createdAt: createdAt,
      updatedAt: updatedAt,
      taxpayerName: taxpayerName,
      taxpayerNik: taxpayerNik,
    );
  }

  @override
  List<Object?> get props => [
        id,
        subscriptionNo,
        taxpayerId,
        address,
        tariffCode,
        tariffAmount,
        status,
        unpaidBillsCount,
        unpaidAmount,
        villageId,
        tariffZoneId,
        notes,
        createdAt,
        updatedAt,
        taxpayerName,
        taxpayerNik,
      ];
}

/// Paginated response untuk list langganan
class LanggananListResponse extends Equatable {
  const LanggananListResponse({
    required this.data,
    required this.total,
    required this.page,
    required this.perPage,
  });

  final List<LanggananModel> data;
  final int total;
  final int page;
  final int perPage;

  @override
  List<Object?> get props => [data, total, page, perPage];
}
