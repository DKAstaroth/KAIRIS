class InventoryItem {
  final int id;
  final String name;
  final String rarity; // "COMMON", "RARE", "EPIC"

  InventoryItem({required this.id, required this.name, required this.rarity});

  factory InventoryItem.fromJson(Map<String, dynamic> json) {
    return InventoryItem(
      id: json['id'],
      name: json['name'],
      rarity: json['rarity'],
    );
  }
}