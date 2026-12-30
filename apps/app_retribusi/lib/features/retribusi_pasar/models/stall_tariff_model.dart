import 'package:intl/intl.dart';

/// Model untuk tarif lapak (stall tariff).
class StallTariffModel {
  const StallTariffModel({
    required this.id,
    required this.stallType,
    this.tierLabel,
    this.minAreaM2,
    this.maxAreaM2,
    required this.tariffAmount,
    required this.billingPeriod,
  });

  final int id;
  final String stallType;
  final String? tierLabel;
  final double? minAreaM2;
  final double? maxAreaM2;
  final double tariffAmount;
  final String billingPeriod;

  factory StallTariffModel.fromJson(Map<String, dynamic> json) {
    return StallTariffModel(
      id: json['id'] as int,
      stallType: (json['stall_type'] as String?) ?? '',
      tierLabel: json['tier_label'] as String?,
      minAreaM2: (json['min_area_m2'] as num?)?.toDouble(),
      maxAreaM2: (json['max_area_m2'] as num?)?.toDouble(),
      tariffAmount: (json['tariff_amount'] as num?)?.toDouble() ?? 0.0,
      billingPeriod: (json['billing_period'] as String?) ?? '',
    );
  }

  bool get isKiosOrBalairung =>
      stallType.toUpperCase() == 'KIOS' ||
      stallType.toUpperCase() == 'BALAIRUNG';

  String get displayLabel {
    final buffer = StringBuffer();
    if (tierLabel != null && tierLabel!.isNotEmpty) {
      buffer.write(tierLabel);
    } else {
      buffer.write(_stallTypeLabel);
    }
    // Area range
    if (minAreaM2 != null && minAreaM2! > 0) {
      if (maxAreaM2 != null) {
        buffer.write(' (${minAreaM2!.toStringAsFixed(0)}–${maxAreaM2!.toStringAsFixed(0)} m²)');
      } else {
        buffer.write(' (≥ ${minAreaM2!.toStringAsFixed(0)} m²)');
      }
    }
    // Tariff
    final fmt = NumberFormat('#,###', 'id_ID');
    buffer.write(' • Rp ${fmt.format(tariffAmount)}/${_billingLabel}');
    return buffer.toString();
  }

  String get _stallTypeLabel => switch (stallType.toUpperCase()) {
        'PKL' => 'PKL',
        'LOS_KERING' => 'Los Kering',
        'LOS_BASAH' => 'Los Basah',
        'LAINNYA' => 'Lainnya',
        _ => stallType,
      };

  String get _billingLabel => switch (billingPeriod.toUpperCase()) {
        'PER_HARI' => 'hari',
        'PER_MINGGU' => 'minggu',
        'PER_BULAN' => 'bln',
        'PER_TAHUN' => 'thn',
        _ => billingPeriod,
      };

  @override
  bool operator ==(Object other) =>
      other is StallTariffModel && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
