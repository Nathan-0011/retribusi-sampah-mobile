/// Item catalog dari setup_config (RENTAL_PURPOSE, RENTAL_PERIODICITY, dll.)
class CatalogItem {
  const CatalogItem({required this.id, required this.name});

  final int id;
  final String name;

  factory CatalogItem.fromJson(Map<String, dynamic> json) {
    final rawId = json['item_id'] ?? json['id'];
    return CatalogItem(
      id: (rawId as num).toInt(),
      name: json['name'] as String? ?? '',
    );
  }
}
