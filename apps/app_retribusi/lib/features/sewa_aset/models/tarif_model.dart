/// Model untuk individual asset tariff (dari tabel asset_individual_tariffs).
class TarifAset {
  const TarifAset({
    required this.id,
    required this.asset,
    required this.tariffAmount,
    required this.effectiveDate,
    this.expiredDate,
    this.reason,
    this.isValued = false,
    this.valuationDate,
    this.assessorName,
    this.landPrice,
    this.buildingPrice,
    this.periodicityCode,
    this.approvedBy,
    this.approvedAt,
    this.createdAt,
  });

  final int id;
  final TarifAsetInfo asset;
  final double tariffAmount;
  final String effectiveDate;
  final String? expiredDate;
  final String? reason;
  final bool isValued;
  final String? valuationDate;
  final String? assessorName;
  final double? landPrice;
  final double? buildingPrice;
  final String? periodicityCode;
  final String? approvedBy;
  final String? approvedAt;
  final String? createdAt;

  factory TarifAset.fromJson(Map<String, dynamic> json) {
    final approval = json['approval'] as Map<String, dynamic>? ?? {};
    return TarifAset(
      id: json['id'] as int,
      asset: TarifAsetInfo.fromJson(json['asset'] as Map<String, dynamic>),
      tariffAmount: _toDouble(json['tariff_amount']),
      effectiveDate: json['effective_date'] as String? ?? '',
      expiredDate: json['expired_date'] as String?,
      reason: json['reason'] as String?,
      isValued: json['is_valued'] as bool? ?? false,
      valuationDate: json['valuation_date'] as String?,
      assessorName: json['assessor_name'] as String?,
      landPrice: json['land_price'] != null ? _toDouble(json['land_price']) : null,
      buildingPrice: json['building_price'] != null ? _toDouble(json['building_price']) : null,
      periodicityCode: json['periodicity_code'] as String?,
      approvedBy: approval['approved_by'] as String?,
      approvedAt: approval['approved_at'] as String?,
      createdAt: json['created_at'] as String?,
    );
  }

  static double _toDouble(dynamic v) {
    if (v == null) return 0;
    if (v is num) return v.toDouble();
    return double.tryParse(v.toString()) ?? 0;
  }

  /// Tampilan periodisitas dalam Bahasa Indonesia
  String get periodicityLabel {
    switch (periodicityCode) {
      case 'BULANAN':
        return 'per Bulan';
      case 'TRIWULAN':
        return 'per 3 Bulan';
      case 'SEMESTER':
        return 'per 6 Bulan';
      case 'TAHUNAN':
        return 'per Tahun';
      case 'SEKALI_BAYAR':
        return 'Sekali Bayar';
      default:
        return periodicityCode ?? '';
    }
  }

  /// Status berlaku atau sudah berakhir
  bool get isActive {
    if (expiredDate == null) return true;
    try {
      return DateTime.parse(expiredDate!).isAfter(DateTime.now());
    } catch (_) {
      return true;
    }
  }
}

class TarifAsetInfo {
  const TarifAsetInfo({
    required this.id,
    required this.code,
    required this.name,
    this.areaM2,
    this.address,
  });

  final int id;
  final String code;
  final String name;
  final double? areaM2;
  final String? address;

  factory TarifAsetInfo.fromJson(Map<String, dynamic> json) {
    double? area;
    if (json['area_m2'] != null) {
      area = double.tryParse(json['area_m2'].toString());
    }
    return TarifAsetInfo(
      id: json['id'] as int,
      code: json['code'] as String? ?? '',
      name: json['name'] as String? ?? '',
      areaM2: area,
      address: json['address'] as String?,
    );
  }
}
