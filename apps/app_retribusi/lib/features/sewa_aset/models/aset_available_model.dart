/// Aset yang berstatus AVAILABLE — dapat disewa masyarakat
///
/// Source: GET /api/v1/mobile/applications/assets
/// Fields sesuai backend: id, asset_code, asset_name, asset_type, location
class AsetAvailable {
  const AsetAvailable({
    required this.id,
    required this.assetCode,
    required this.name,
    required this.assetTypeName,
    this.location,
  });

  final int id;
  final String assetCode;
  final String name;
  final String assetTypeName;
  final String? location;

  factory AsetAvailable.fromJson(Map<String, dynamic> json) {
    // asset_type bisa berupa object {id, code, name, tariff_unit} atau string
    final assetTypeRaw = json['asset_type'];
    final assetTypeName = assetTypeRaw is Map<String, dynamic>
        ? assetTypeRaw['name'] as String? ?? '-'
        : assetTypeRaw as String? ?? json['asset_type_name'] as String? ?? '-';

    return AsetAvailable(
      id: (json['id'] as num).toInt(),
      assetCode: json['code'] as String? ?? json['asset_code'] as String? ?? '',
      name: json['name'] as String? ?? json['asset_name'] as String? ?? '',
      assetTypeName: assetTypeName,
      location: json['address'] as String? ?? json['location'] as String?,
    );
  }
}
