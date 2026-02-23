import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:mobile_app/features/dashboard/presentation/dashboard_screen.dart';
import 'package:mobile_app/features/dashboard/data/quest_repository.dart';
import 'package:mobile_app/features/dashboard/domain/inventory_item_model.dart'; 

// --- MIS PROVEEDORES DE DATOS ---
final inventoryProvider = FutureProvider((ref) async {
  return ref.read(questRepositoryProvider).fetchInventory();
});

final shopProvider = FutureProvider((ref) async {
  return ref.read(questRepositoryProvider).fetchShopItems();
});

class LootScreen extends ConsumerWidget {
  const LootScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userAsync = ref.watch(userProvider);
    final shopAsync = ref.watch(shopProvider);
    final inventoryAsync = ref.watch(inventoryProvider);

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // --- MI CABECERA DE RECURSOS ---
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  border: Border(bottom: BorderSide(color: Colors.white.withValues(alpha: 0.05))),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      "MERCADO & BOTÍN",
                      style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold, letterSpacing: 1.5),
                    ),
                    userAsync.when(
                      data: (user) => Row(
                        children: [
                          Icon(LucideIcons.package, color: Colors.blueAccent.withValues(alpha: 0.8), size: 18),
                          const SizedBox(width: 5),
                          Text("${user.chests}", style: const TextStyle(color: Colors.blueAccent, fontWeight: FontWeight.bold)),
                          const SizedBox(width: 15),
                          const Icon(LucideIcons.coins, color: Colors.amber, size: 18),
                          const SizedBox(width: 5),
                          Text("${user.gold}", style: const TextStyle(color: Colors.amber, fontWeight: FontWeight.bold)),
                        ],
                      ),
                      loading: () => const SizedBox.shrink(),
                      error: (e, s) => const SizedBox.shrink(),
                    ),
                  ],
                ),
              ),

              // --- SECCIÓN 1: EL CATÁLOGO DE LA TIENDA ---
              Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    const Icon(LucideIcons.store, color: Colors.amber, size: 20),
                    const SizedBox(width: 10),
                    Text("TIENDA DE RECOMPENSAS", style: Theme.of(context).textTheme.titleMedium?.copyWith(color: Colors.grey)),
                  ],
                ),
              ),
              
              shopAsync.when(
                data: (items) => ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    final item = items[index];
                    return _ShopItemCard(item: item);
                  },
                ),
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (err, stack) => Center(child: Text("Error al cargar la tienda: $err", style: const TextStyle(color: Colors.red))),
              ),

              const SizedBox(height: 20),
              Divider(color: Colors.white.withValues(alpha: 0.05), thickness: 1),

              // --- SECCIÓN 2: MIS COFRES Y BOTÍN ---
              Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const Icon(LucideIcons.backpack, color: Colors.white, size: 20),
                        const SizedBox(width: 10),
                        Text("MI INVENTARIO", style: Theme.of(context).textTheme.titleMedium?.copyWith(color: Colors.grey)),
                      ],
                    ),
                    userAsync.whenData((user) => user.chests > 0
                      ? ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blueAccent.withValues(alpha: 0.2),
                            foregroundColor: Colors.blueAccent,
                            elevation: 0,
                          ),
                          icon: const Icon(LucideIcons.unlock, size: 16),
                          label: const Text("ABRIR COFRE"),
                          onPressed: () async {
                            try {
                              await ref.read(questRepositoryProvider).openChest();
                              ref.invalidate(userProvider);
                              ref.invalidate(inventoryProvider);
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("¡Cofre abierto con éxito!")));
                              }
                            } catch (e) {
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                                  content: Text(e.toString().replaceAll('Exception: ', '')),
                                  backgroundColor: Colors.redAccent,
                                ));
                              }
                            }
                          },
                        )
                      : const SizedBox.shrink()
                    ).value ?? const SizedBox.shrink()
                  ],
                ),
              ),

              inventoryAsync.when(
                data: (inventory) {
                  if (inventory.isEmpty) {
                    return const Center(
                      child: Padding(
                        padding: EdgeInsets.all(40.0),
                        child: Text("Tu inventario está vacío. Completa misiones para ganar cofres o compra en la tienda.", textAlign: TextAlign.center, style: TextStyle(color: Colors.grey)),
                      ),
                    );
                  }
                  return ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    itemCount: inventory.length,
                    itemBuilder: (context, index) {
                      final invItem = inventory[index];
                      return _InventoryItemCard(item: invItem); 
                    },
                  );
                },
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (err, stack) => Center(child: Text("Error al cargar inventario: $err", style: const TextStyle(color: Colors.red))),
              ),
              const SizedBox(height: 50),
            ],
          ),
        ),
      ),
    );
  }
}

// --- WIDGET INTERNO: TARJETA DE LA TIENDA ---
class _ShopItemCard extends ConsumerWidget {
  final ShopItem item;
  const _ShopItemCard({required this.item});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    IconData itemIcon = LucideIcons.box;
    Color itemColor = Colors.amber;

    if (item.type == "CONSUMABLE") {
      itemIcon = LucideIcons.flaskConical;
      itemColor = Colors.redAccent;
    } else if (item.equipSlot == "WEAPON") {
      itemIcon = LucideIcons.swords;
      itemColor = Colors.orangeAccent;
    } else if (item.equipSlot == "HEAD") {
      itemIcon = LucideIcons.crown;
      itemColor = Colors.blueAccent;
    } else if (item.equipSlot == "BODY") {
      itemIcon = LucideIcons.shield;
      itemColor = Colors.greenAccent;
    } else if (item.equipSlot == "ACCESSORY") {
      itemIcon = LucideIcons.gem;
      itemColor = Colors.purpleAccent;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E1E),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: itemColor.withValues(alpha: 0.1)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: Colors.black, shape: BoxShape.circle, border: Border.all(color: itemColor.withValues(alpha: 0.5))),
            child: Icon(itemIcon, color: itemColor, size: 20),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 4),
                Text(item.description, style: TextStyle(color: Colors.grey.withValues(alpha: 0.8), fontSize: 12)),
                
                Row(
                  children: [
                    if (item.statBonus != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 6, right: 10),
                        child: Text(item.statBonus!, style: TextStyle(color: itemColor, fontSize: 10, fontWeight: FontWeight.bold)),
                      ),
                    
                    // ETIQUETA DE EXCLUSIVIDAD DE CLASE
                    if (item.requiredClass != null)
                      Container(
                        margin: const EdgeInsets.only(top: 6),
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: item.requiredClass == "WARRIOR" ? Colors.red.withValues(alpha: 0.1) : Colors.blue.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(color: item.requiredClass == "WARRIOR" ? Colors.red.withValues(alpha: 0.5) : Colors.blue.withValues(alpha: 0.5))
                        ),
                        child: Text(
                          item.requiredClass == "WARRIOR" ? "SOLO GUERRERO" : "SOLO MAGO",
                          style: TextStyle(
                            color: item.requiredClass == "WARRIOR" ? Colors.redAccent : Colors.blueAccent, 
                            fontSize: 8, fontWeight: FontWeight.bold, letterSpacing: 1
                          ),
                        ),
                      )
                  ],
                )
              ],
            ),
          ),
          const SizedBox(width: 10),
          
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.amber.withValues(alpha: 0.2),
              foregroundColor: Colors.amber,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              elevation: 0,
            ),
            onPressed: () async {
              try {
                final msg = await ref.read(questRepositoryProvider).buyItem(item.id);
                ref.invalidate(userProvider);
                ref.invalidate(inventoryProvider);
                
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                    content: Text(msg, style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
                    backgroundColor: Colors.amber,
                  ));
                }
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                    content: Text(e.toString().replaceAll('Exception: ', ''), style: const TextStyle(color: Colors.white)),
                    backgroundColor: Colors.redAccent,
                  ));
                }
              }
            },
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text("${item.cost}", style: const TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(width: 4),
                const Icon(LucideIcons.coins, size: 14),
              ],
            ),
          )
        ],
      ),
    );
  }
}

// --- WIDGET INTERNO: TARJETA DE INVENTARIO ---
class _InventoryItemCard extends StatelessWidget {
  final InventoryItem item;
  const _InventoryItemCard({required this.item});

  @override
  Widget build(BuildContext context) {
    Color rarityColor = Colors.grey;
    if (item.rarity == "RARE") rarityColor = Colors.blueAccent;
    if (item.rarity == "EPIC") rarityColor = Colors.purpleAccent;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: rarityColor.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: item.isEquipped ? rarityColor : rarityColor.withValues(alpha: 0.3), width: item.isEquipped ? 2 : 1),
      ),
      child: Row(
        children: [
          Icon(item.itemType == "EQUIPMENT" ? LucideIcons.shieldCheck : LucideIcons.award, color: rarityColor),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                
                Row(
                  children: [
                    if (item.statBonus != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 4, right: 10),
                        child: Text(item.statBonus!, style: TextStyle(color: rarityColor, fontSize: 10, fontWeight: FontWeight.bold)),
                      ),
                      
                    // ETIQUETA DE EXCLUSIVIDAD EN EL INVENTARIO
                    if (item.requiredClass != null)
                      Container(
                        margin: const EdgeInsets.only(top: 4),
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: item.requiredClass == "WARRIOR" ? Colors.red.withValues(alpha: 0.1) : Colors.blue.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(color: item.requiredClass == "WARRIOR" ? Colors.red.withValues(alpha: 0.5) : Colors.blue.withValues(alpha: 0.5))
                        ),
                        child: Text(
                          item.requiredClass == "WARRIOR" ? "SOLO GUERRERO" : "SOLO MAGO",
                          style: TextStyle(
                            color: item.requiredClass == "WARRIOR" ? Colors.redAccent : Colors.blueAccent, 
                            fontSize: 8, fontWeight: FontWeight.bold, letterSpacing: 1
                          ),
                        ),
                      )
                  ],
                ),
              ],
            ),
          ),
          if (item.isEquipped)
            const Icon(LucideIcons.checkCircle2, color: Colors.green, size: 16),
        ],
      ),
    );
  }
}