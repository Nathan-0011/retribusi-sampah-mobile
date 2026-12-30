/// Model untuk data Perioditas Sewa dari catalog RENTAL_PERIODICITY.
class PeriodicityModel {
  const PeriodicityModel({
    required this.itemId,
    required this.code,
    required this.name,
  });

  final int itemId;
  final String code;
  final String name;

  factory PeriodicityModel.fromJson(Map<String, dynamic> json) {
    return PeriodicityModel(
      itemId: (json['item_id'] as num).toInt(),
      code: json['code'] as String? ?? '',
      name: json['name'] as String? ?? json['label'] as String? ?? '',
    );
  }

  @override
  bool operator ==(Object other) =>
      other is PeriodicityModel && other.itemId == itemId;

  @override
  int get hashCode => itemId.hashCode;
}
