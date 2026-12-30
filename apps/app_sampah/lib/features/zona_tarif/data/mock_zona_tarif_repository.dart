import 'package:flutter/material.dart';
import 'i_zona_tarif_repository.dart';
import 'zona_tarif_model.dart';

/// Mock Repository - Dummy data untuk development
/// Gunakan ini sementara backend belum fix endpoint zona tarif
class MockZonaTarifRepository implements IZonaTarifRepository {
  const MockZonaTarifRepository();

  /// Dummy zona tarif data
  static final _dummyData = [
    ZonaTarif(
      id: 1,
      code: 'ZONA_A',
      namaZona: 'Zona A - Pusat Kota',
      tarifPerBulan: 50000,
      keterangan: 'Area pusat kota dengan akses optimal',
      isActive: true,
      color: const Color(0xFF00B14F), // Green
      rawPayload: {
        'id': 1,
        'code': 'ZONA_A',
        'name': 'Zona A - Pusat Kota',
        'tariff_amount': 50000,
        'description': 'Area pusat kota dengan akses optimal',
        'is_active': true,
        'color_hex': '#00B14F',
      },
    ),
    ZonaTarif(
      id: 2,
      code: 'ZONA_B',
      namaZona: 'Zona B - Pinggiran',
      tarifPerBulan: 35000,
      keterangan: 'Area pinggiran dengan jarak sedang',
      isActive: true,
      color: const Color(0xFF1E88E5), // Blue
      rawPayload: {
        'id': 2,
        'code': 'ZONA_B',
        'name': 'Zona B - Pinggiran',
        'tariff_amount': 35000,
        'description': 'Area pinggiran dengan jarak sedang',
        'is_active': true,
        'color_hex': '#1E88E5',
      },
    ),
    ZonaTarif(
      id: 3,
      code: 'ZONA_C',
      namaZona: 'Zona C - Terpencil',
      tarifPerBulan: 25000,
      keterangan: 'Area terpencil dengan jarak jauh',
      isActive: true,
      color: const Color(0xFFFFC107), // Amber
      rawPayload: {
        'id': 3,
        'code': 'ZONA_C',
        'name': 'Zona C - Terpencil',
        'tariff_amount': 25000,
        'description': 'Area terpencil dengan jarak jauh',
        'is_active': true,
        'color_hex': '#FFC107',
      },
    ),
    ZonaTarif(
      id: 4,
      code: 'ZONA_KHUSUS',
      namaZona: 'Zona Khusus - Industri',
      tarifPerBulan: 75000,
      keterangan: 'Area industri dengan tarif khusus',
      isActive: true,
      color: const Color(0xFFE53935), // Red
      rawPayload: {
        'id': 4,
        'code': 'ZONA_KHUSUS',
        'name': 'Zona Khusus - Industri',
        'tariff_amount': 75000,
        'description': 'Area industri dengan tarif khusus',
        'is_active': true,
        'color_hex': '#E53935',
      },
    ),
  ];

  /// Return dummy zona tarif data
  /// Simulate network delay dengan Future.delayed
  Future<List<ZonaTarif>> getZonaTarif() async {
    // Simulate network delay (500ms)
    await Future.delayed(const Duration(milliseconds: 500));

    print(
        '🟡 [MockZonaTarifRepository] Returning ${_dummyData.length} dummy zona tarif');
    return _dummyData;
  }

  /// Return single zona tarif by id
  Future<ZonaTarif?> getZonaTarifById(int id) async {
    await Future.delayed(const Duration(milliseconds: 300));
    try {
      return _dummyData.firstWhere((zona) => zona.id == id);
    } catch (_) {
      return null;
    }
  }

  /// Get total zona tarif
  int getTotalZonaTarif() => _dummyData.length;

  /// Get max tarif
  double getMaxTarif() => _dummyData.fold<double>(
        0,
        (max, zona) => zona.tarifPerBulan > max ? zona.tarifPerBulan : max,
      );

  /// Get min tarif
  double getMinTarif() => _dummyData.fold<double>(
        double.infinity,
        (min, zona) => zona.tarifPerBulan < min ? zona.tarifPerBulan : min,
      );
}
