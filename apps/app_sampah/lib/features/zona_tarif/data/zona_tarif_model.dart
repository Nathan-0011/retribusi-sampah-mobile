import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

class ZonaTarif extends Equatable {
  const ZonaTarif({
    required this.id,
    required this.code,
    required this.namaZona,
    required this.tarifPerBulan,
    required this.keterangan,
    required this.isActive,
    required this.color,
    this.rawPayload = const {},
  });

  final int id;
  final String code;
  final String namaZona;
  final double tarifPerBulan;
  final String keterangan;
  final bool isActive;
  final Color color;
  final Map<String, dynamic> rawPayload;

  factory ZonaTarif.fromJson(Map<String, dynamic> json) {
    Color parsedColor = const Color(0xFF00B14F);
    final hex = json['color_hex'] as String?;
    if (hex != null && hex.length >= 7) {
      try {
        parsedColor = Color(int.parse(hex.replaceFirst('#', '0xFF')));
      } catch (_) {}
    }

    return ZonaTarif(
      id: (json['id'] as num).toInt(),
      code: json['code'] as String? ?? '',
      namaZona: json['name'] as String? ?? '',
      tarifPerBulan: ((json['tariff_amount'] ?? 0) as num).toDouble(),
      keterangan: json['description'] as String? ?? '',
      isActive: json['is_active'] as bool? ?? true,
      color: parsedColor,
      rawPayload: json,
    );
  }

  @override
  List<Object?> get props =>
      [id, code, namaZona, tarifPerBulan, isActive, rawPayload];
}
