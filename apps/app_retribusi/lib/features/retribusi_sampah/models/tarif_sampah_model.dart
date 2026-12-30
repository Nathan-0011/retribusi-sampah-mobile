import 'package:flutter/material.dart';

/// Model zona tarif retribusi sampah
/// Source: GET /garbage-collection/api/v1/mobile/garbage/tariff-zones
class TarifSampahModel {
  const TarifSampahModel({
    required this.id,
    required this.code,
    required this.namaZona,
    required this.tarifPerBulan,
    required this.keterangan,
    required this.isActive,
    this.color = const Color(0xFFD97706),
  });

  final int id;
  final String code;
  final String namaZona;
  final double tarifPerBulan;
  final String keterangan;
  final bool isActive;
  final Color color;

  factory TarifSampahModel.fromJson(Map<String, dynamic> json) {
    Color color = const Color(0xFFD97706);
    final hex = json['color_hex'] as String?;
    if (hex != null && hex.length >= 7) {
      try {
        color = Color(int.parse(hex.replaceFirst('#', '0xFF')));
      } catch (_) {}
    }
    return TarifSampahModel(
      id: (json['id'] as num).toInt(),
      code: json['code'] as String? ?? '',
      namaZona: json['name'] as String? ?? json['zone_name'] as String? ?? '',
      tarifPerBulan:
          ((json['tariff_amount'] ?? json['tariff_per_month'] ?? 0) as num)
              .toDouble(),
      keterangan:
          json['description'] as String? ?? json['keterangan'] as String? ?? '',
      isActive: json['is_active'] as bool? ?? true,
      color: color,
    );
  }

  String get formattedTarif {
    final s = tarifPerBulan
        .toInt()
        .toString()
        .replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+$)'), (m) => '${m[1]}.');
    return 'Rp $s / bulan';
  }
}
