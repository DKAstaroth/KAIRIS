class InventoryItem {
  final int id;
  final String name;
  final String rarity;
  final String itemType; 
  final String? equipSlot; 
  final bool isEquipped;
  final String? statBonus;
  // NUEVO: La clase requerida
  final String? requiredClass;

  InventoryItem({
    required this.id, required this.name, required this.rarity, required this.itemType,
    this.equipSlot, this.isEquipped = false, this.statBonus, this.requiredClass,
  });

  factory InventoryItem.fromJson(Map<String, dynamic> json) {
    return InventoryItem(
      id: json['id'], name: json['name'], rarity: json['rarity'],
      itemType: json['item_type'] ?? 'LOOT', equipSlot: json['equip_slot'],
      isEquipped: json['is_equipped'] ?? false, statBonus: json['stat_bonus'],
      requiredClass: json['required_class'],
    );
  }
}

class ShopItem {
  final String id; final String name; final String description;
  final int cost; final String type; final String? equipSlot;
  final String? statBonus; final String? requiredClass;

  ShopItem({
    required this.id, required this.name, required this.description, 
    required this.cost, required this.type, this.equipSlot, this.statBonus, this.requiredClass,
  });

  factory ShopItem.fromJson(Map<String, dynamic> json) {
    return ShopItem(
      id: json['id'], name: json['name'], description: json['description'],
      cost: json['cost'], type: json['type'], equipSlot: json['equip_slot'],
      statBonus: json['stat_bonus'], requiredClass: json['required_class'],
    );
  }
}