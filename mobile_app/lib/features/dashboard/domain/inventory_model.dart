class InventoryItem {
  final int id;
  final String name;
  final String rarity;
  // NUEVO ADN DE EQUIPAMIENTO
  final String itemType; 
  final String? equipSlot; 
  final bool isEquipped;
  final String? statBonus;

  InventoryItem({
    required this.id,
    required this.name,
    required this.rarity,
    required this.itemType,
    this.equipSlot,
    this.isEquipped = false,
    this.statBonus,
  });

  factory InventoryItem.fromJson(Map<String, dynamic> json) {
    return InventoryItem(
      id: json['id'],
      name: json['name'],
      rarity: json['rarity'],
      itemType: json['item_type'] ?? 'LOOT',
      equipSlot: json['equip_slot'],
      isEquipped: json['is_equipped'] ?? false,
      statBonus: json['stat_bonus'],
    );
  }
}

// También actualizamos el modelo de la Tienda para que lea las estadísticas
class ShopItem {
  final String id;
  final String name;
  final String description;
  final int cost;
  final String type;
  final String? equipSlot;
  final String? statBonus;

  ShopItem({
    required this.id, 
    required this.name, 
    required this.description, 
    required this.cost, 
    required this.type, 
    this.equipSlot, 
    this.statBonus
  });

  factory ShopItem.fromJson(Map<String, dynamic> json) {
    return ShopItem(
      id: json['id'],
      name: json['name'],
      description: json['description'],
      cost: json['cost'],
      type: json['type'],
      equipSlot: json['equip_slot'],
      statBonus: json['stat_bonus'],
    );
  }
}