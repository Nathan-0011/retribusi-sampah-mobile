/// Model untuk data Pasar dari endpoint GET /traditional/api/v1/mobile/markets
class PasarModel {
  const PasarModel({
    required this.id,
    required this.code,
    required this.name,
    this.address,
    this.status = 'ACTIVE',
    this.stallCount,
    this.occupiedCount,
    this.uptdCode,
    this.payload,
  });

  final int id;
  final String code;
  final String name;
  final String? address;
  final String status;
  final int? stallCount;
  final int? occupiedCount;
  final String? uptdCode;
  final Map<String, dynamic>? payload;

  bool get isActive => status.toUpperCase() == 'ACTIVE';

  int get availableCount {
    if (stallCount == null || occupiedCount == null) return 0;
    return stallCount! - occupiedCount!;
  }

  factory PasarModel.fromJson(Map<String, dynamic> json) {
    return PasarModel(
      id: (json['id'] as num).toInt(),
      code: json['code'] as String? ?? '',
      name: json['name'] as String? ?? '',
      address: json['address'] as String?,
      status: json['status'] as String? ?? 'ACTIVE',
      stallCount: (json['stall_count'] as num?)?.toInt(),
      occupiedCount: (json['occupied_count'] as num?)?.toInt(),
      uptdCode: json['uptd_code'] as String?,
      payload: json['payload'] is Map<String, dynamic> ? json['payload'] as Map<String, dynamic> : null,
    );
  }
}

/// Model untuk data Lapak/Kios dari endpoint
/// GET /traditional/api/v1/mobile/markets/{id}/stalls
class LapakModel {
  const LapakModel({
    required this.id,
    required this.marketId,
    required this.code,
    required this.stallType,
    this.marketName,
    this.marketCode,
    this.name,
    this.areaM2,
    this.tariffAmount,
    this.billingPeriod,
    this.tariffPerDay,
    this.stallTariffId,
    this.requiresSip = false,
    this.status = 'ACTIVE',
    this.activeTaxpayerId,
    this.activeSipNumber,
    this.activeSipUntil,
  });

  final int id;
  final int marketId;
  final String code;
  final String stallType;
  final String? marketName;
  final String? marketCode;
  final String? name;
  final double? areaM2;
  final int? tariffAmount;
  final String? billingPeriod;
  final int? tariffPerDay;
  final int? stallTariffId;
  final bool requiresSip;
  final String status;
  final int? activeTaxpayerId;
  final String? activeSipNumber;
  final String? activeSipUntil;

  bool get isActive => status.toUpperCase() == 'ACTIVE';
  bool get isOccupied => activeTaxpayerId != null;
  bool get isAvailable => status.toUpperCase() == 'VACANT';

  String get statusLabel => switch (status.toUpperCase()) {
        'VACANT' => 'Kosong',
        'ACTIVE' => 'Aktif',
        'OCCUPIED' => 'Terisi',
        'MAINTENANCE' => 'Pemeliharaan',
        _ => status,
      };

  bool get isKiosOrBalairung {
    final t = stallType.toUpperCase();
    return t == 'KIOS' || t == 'BALAIRUNG';
  }

  String get stallTypeLabel => switch (stallType.toUpperCase()) {
        'KIOS' => 'Kios',
        'LOS_BASAH' => 'Los Basah',
        'LOS_KERING' => 'Los Kering',
        'PKL' => 'PKL',
        'BALAIRUNG' => 'Balairung',
        'LAINNYA' => 'Lainnya',
        _ => stallType,
      };

  String get billingPeriodLabel => switch (billingPeriod?.toUpperCase()) {
        'DAILY' => 'Harian',
        'MONTHLY' => 'Bulanan',
        'YEARLY' => 'Tahunan',
        _ => billingPeriod ?? '-',
      };

  String get formattedTariff {
    if (tariffAmount == null) return '-';
    final formatted = tariffAmount!
        .toString()
        .replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+$)'), (m) => '${m[1]}.');
    return 'Rp $formatted';
  }

  factory LapakModel.fromJson(Map<String, dynamic> json) {
    return LapakModel(
      id: (json['id'] as num).toInt(),
      marketId: (json['market_id'] as num).toInt(),
      code: json['code'] as String? ?? '',
      stallType: json['stall_type'] as String? ?? 'LAINNYA',
      marketName: json['market_name'] as String?,
      marketCode: json['market_code'] as String?,
      name: json['name'] as String?,
      areaM2: (json['area_m2'] as num?)?.toDouble(),
      tariffAmount: (json['tariff_amount'] as num?)?.toInt(),
      billingPeriod: json['billing_period'] as String?,
      tariffPerDay: (json['tariff_per_day'] as num?)?.toInt(),
      stallTariffId: (json['stall_tariff_id'] as num?)?.toInt(),
      requiresSip: json['requires_sip'] as bool? ?? false,
      status: json['status'] as String? ?? 'ACTIVE',
      activeTaxpayerId: (json['active_taxpayer_id'] as num?)?.toInt(),
      activeSipNumber: json['active_sip_number'] as String?,
      activeSipUntil: json['active_sip_until'] as String?,
    );
  }
}
