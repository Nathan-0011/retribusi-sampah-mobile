/// Ringkasan statistik dashboard Sewa Aset untuk hero header
///
/// Source: GET /api/v1/mobile/applications/summary
class SewaAsetSummary {
  const SewaAsetSummary({
    required this.asetAktif,
    required this.permohonanBaru,
  });

  final int asetAktif;
  final int permohonanBaru;

  factory SewaAsetSummary.fromJson(Map<String, dynamic> json) {
    final data = json['data'] as Map<String, dynamic>? ?? json;
    return SewaAsetSummary(
      asetAktif: (data['aset_aktif'] as num?)?.toInt() ?? 0,
      permohonanBaru: (data['permohonan_baru'] as num?)?.toInt() ?? 0,
    );
  }
}
