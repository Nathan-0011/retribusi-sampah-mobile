import 'package:intl/intl.dart';

/// Model untuk data perjanjian sewa aset dari
/// GET /api/v1/mobile/agreements/my-agreements
/// GET /api/v1/mobile/agreements/my-agreements/{id}
class PerjanjianModel {
  const PerjanjianModel({
    required this.id,
    required this.applicationId,
    required this.agreementNumber,
    required this.assetId,
    this.assetCode,
    this.assetName,
    this.assetType,
    this.assetAddress,
    required this.startDate,
    required this.endDate,
    required this.durationValue,
    required this.durationUnit,
    required this.annualFee,
    this.periodicityCode,
    required this.status,
    this.createdAt,
    // Detail-only fields
    this.npwrd,
    this.ratificationDate,
    this.ratifiedBy,
    this.landArea,
    this.buildingArea,
    this.billingCode,
    this.docAgreementUrl,
    this.notes,
    this.terminatedAt,
    this.terminationReason,
    this.createdBy,
    this.updatedAt,
  });

  final int id;
  final int applicationId;
  final String agreementNumber;
  final int assetId;
  final String? assetCode;
  final String? assetName;
  final String? assetType;
  final String? assetAddress;
  final String startDate;
  final String endDate;
  final int durationValue;
  final String durationUnit;
  final double annualFee;
  final String? periodicityCode;
  final String status;
  final String? createdAt;
  // Detail-only fields
  final String? npwrd;
  final String? ratificationDate;
  final String? ratifiedBy;
  final double? landArea;
  final double? buildingArea;
  final String? billingCode;
  final String? docAgreementUrl;
  final String? notes;
  final String? terminatedAt;
  final String? terminationReason;
  final String? createdBy;
  final String? updatedAt;

  factory PerjanjianModel.fromJson(Map<String, dynamic> json) {
    return PerjanjianModel(
      id: json['id'] as int,
      applicationId: json['application_id'] as int,
      agreementNumber: json['agreement_number'] as String,
      assetId: json['asset_id'] as int,
      assetCode: json['asset_code'] as String?,
      assetName: json['asset_name'] as String?,
      assetType: json['asset_type'] as String?,
      assetAddress: json['asset_address'] as String?,
      startDate: json['start_date'] as String,
      endDate: json['end_date'] as String,
      durationValue: json['duration_value'] as int,
      durationUnit: json['duration_unit'] as String,
      annualFee: (json['annual_fee'] as num).toDouble(),
      periodicityCode: json['periodicity_code'] as String?,
      status: json['status'] as String,
      createdAt: json['created_at'] as String?,
      npwrd: json['npwrd'] as String?,
      ratificationDate: json['ratification_date'] as String?,
      ratifiedBy: json['ratified_by'] as String?,
      landArea: json['land_area'] != null ? (json['land_area'] as num).toDouble() : null,
      buildingArea: json['building_area'] != null ? (json['building_area'] as num).toDouble() : null,
      billingCode: json['billing_code'] as String?,
      docAgreementUrl: json['doc_agreement_url'] as String?,
      notes: json['notes'] as String?,
      terminatedAt: json['terminated_at'] as String?,
      terminationReason: json['termination_reason'] as String?,
      createdBy: json['created_by'] as String?,
      updatedAt: json['updated_at'] as String?,
    );
  }

  // ── Helpers ────────────────────────────────────────────────────────────────

  String get displayName => assetName ?? assetCode ?? 'Aset #$assetId';

  String get durationLabel {
    final unit = durationUnit == 'year'
        ? 'tahun'
        : durationUnit == 'month'
            ? 'bulan'
            : 'hari';
    return '$durationValue $unit';
  }

  String get annualFeeFormatted {
    final fmt = NumberFormat('#,###', 'id_ID');
    return 'Rp ${fmt.format(annualFee)}';
  }

  String get startDateFormatted {
    try {
      final dt = DateTime.parse(startDate);
      return DateFormat('d MMM yyyy').format(dt);
    } catch (_) {
      return startDate;
    }
  }

  String get endDateFormatted {
    try {
      final dt = DateTime.parse(endDate);
      return DateFormat('d MMM yyyy').format(dt);
    } catch (_) {
      return endDate;
    }
  }

  String get statusLabel {
    switch (status) {
      case 'pending_ratification':
        return 'Menunggu Ratifikasi';
      case 'active':
        return 'Aktif';
      case 'terminated':
        return 'Dihentikan';
      case 'expired':
        return 'Kedaluwarsa';
      default:
        return status;
    }
  }

  bool get isActive => status == 'active';
  bool get isPendingRatification => status == 'pending_ratification';
  bool get isTerminated => status == 'terminated' || status == 'expired';
}
