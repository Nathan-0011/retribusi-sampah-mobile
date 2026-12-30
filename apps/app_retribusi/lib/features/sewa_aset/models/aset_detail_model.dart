/// Model lengkap untuk detail satu aset.
///
/// Source: GET /api/v1/mobile/assets/{id}
/// → proxy ke asset-service: GET /api/v1/assets/{id}
///
/// Struktur response berdasarkan AssetResource.php (mode detail: photos != null):
/// {
///   "ok": true,
///   "data": {
///     "id", "code", "name", "status",
///     "asset_type": { "id", "code", "name", "tariff_unit" },
///     "category":   { "id", "code", "name" },
///     "address", "area_m2", "valuation", "valuation_year", "payload",
///     "latitude", "longitude",
///     "boundary_north", "boundary_south", "boundary_east", "boundary_west",
///     "photos": [ { "id", "url", "caption", "is_primary" }, … ],
///     "documents": [ … ],
///     "rental_config": { … },
///     "updated_at", "created_at"
///   }
/// }
class AsetDetail {
  const AsetDetail({
    required this.id,
    required this.code,
    required this.name,
    required this.status,
    required this.assetType,
    required this.category,
    this.address,
    this.areaM2,
    this.valuation,
    this.valuationYear,
    this.latitude,
    this.longitude,
    this.boundaryNorth,
    this.boundarySouth,
    this.boundaryEast,
    this.boundaryWest,
    this.photos = const [],
    this.payload,
    this.rentalConfig,
    this.updatedAt,
    this.createdAt,
  });

  final int id;
  final String code;
  final String name;
  final String status;
  final AsetTypeInfo assetType;
  final AsetCategoryInfo category;
  final String? address;
  final double? areaM2;
  final int? valuation;
  final int? valuationYear;
  final double? latitude;
  final double? longitude;
  final String? boundaryNorth;
  final String? boundarySouth;
  final String? boundaryEast;
  final String? boundaryWest;
  final List<AsetPhoto> photos;
  final Map<String, dynamic>? payload;
  final Map<String, dynamic>? rentalConfig;
  final DateTime? updatedAt;
  final DateTime? createdAt;

  factory AsetDetail.fromJson(Map<String, dynamic> json) {
    double? _toDouble(dynamic v) {
      if (v == null) return null;
      if (v is num) return v.toDouble();
      return double.tryParse(v.toString());
    }

    int? _toInt(dynamic v) {
      if (v == null) return null;
      if (v is int) return v;
      return int.tryParse(v.toString());
    }

    final photosList = json['photos'];
    return AsetDetail(
      id: _toInt(json['id']) ?? 0,
      code: json['code'] as String? ?? '',
      name: json['name'] as String? ?? '',
      status: json['status'] as String? ?? '',
      assetType: AsetTypeInfo.fromJson(
          (json['asset_type'] as Map<String, dynamic>?) ?? {}),
      category: AsetCategoryInfo.fromJson(
          (json['category'] as Map<String, dynamic>?) ?? {}),
      address: json['address'] as String?,
      areaM2: _toDouble(json['area_m2']),
      valuation: _toInt(json['valuation']),
      valuationYear: _toInt(json['valuation_year']),
      latitude: _toDouble(json['latitude']),
      longitude: _toDouble(json['longitude']),
      boundaryNorth: json['boundary_north'] as String?,
      boundarySouth: json['boundary_south'] as String?,
      boundaryEast: json['boundary_east'] as String?,
      boundaryWest: json['boundary_west'] as String?,
      photos: photosList is List
          ? photosList
              .cast<Map<String, dynamic>>()
              .map(AsetPhoto.fromJson)
              .toList()
          : [],
      payload: json['payload'] as Map<String, dynamic>?,
      rentalConfig: json['rental_config'] as Map<String, dynamic>?,
      updatedAt: _parseDate(json['updated_at']),
      createdAt: _parseDate(json['created_at']),
    );
  }

  static DateTime? _parseDate(dynamic v) {
    if (v == null) return null;
    try {
      return DateTime.parse(v.toString());
    } catch (_) {
      return null;
    }
  }
}

class AsetTypeInfo {
  const AsetTypeInfo({
    required this.id,
    required this.code,
    required this.name,
    this.tariffUnit,
  });
  final int id;
  final String code;
  final String name;
  final String? tariffUnit;

  factory AsetTypeInfo.fromJson(Map<String, dynamic> json) => AsetTypeInfo(
        id: (json['id'] as num?)?.toInt() ?? 0,
        code: json['code'] as String? ?? '',
        name: json['name'] as String? ?? '',
        tariffUnit: json['tariff_unit'] as String?,
      );
}

class AsetCategoryInfo {
  const AsetCategoryInfo({
    required this.id,
    required this.code,
    required this.name,
  });
  final int id;
  final String code;
  final String name;

  factory AsetCategoryInfo.fromJson(Map<String, dynamic> json) =>
      AsetCategoryInfo(
        id: (json['id'] as num?)?.toInt() ?? 0,
        code: json['code'] as String? ?? '',
        name: json['name'] as String? ?? '',
      );
}

class AsetPhoto {
  const AsetPhoto({
    required this.id,
    required this.url,
    this.caption,
    this.isPrimary = false,
  });
  final int id;
  final String url;
  final String? caption;
  final bool isPrimary;

  factory AsetPhoto.fromJson(Map<String, dynamic> json) {
    // API returns storage_path (relative) or url (absolute)
    final storagePath = json['storage_path'] as String?;
    final directUrl = json['url'] as String?;
    final url = directUrl != null && directUrl.isNotEmpty
        ? directUrl
        : storagePath != null
            ? '${const String.fromEnvironment('API_BASE_URL', defaultValue: 'http://10.0.2.2:18088')}/storage/$storagePath'
            : '';
    return AsetPhoto(
      id: (json['id'] as num?)?.toInt() ?? 0,
      url: url,
      caption: json['caption'] as String?,
      isPrimary: json['is_primary'] as bool? ?? false,
    );
  }
}
