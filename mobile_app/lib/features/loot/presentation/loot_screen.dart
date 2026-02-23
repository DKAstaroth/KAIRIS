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

    return DefaultTabController(
      length: 2, // Dos pestañas: Mercado e Inventario
      child: Scaffold(
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // =========================================================
              // CABECERA FIJA SUPERIOR
              // =========================================================
              Container(
                padding: const EdgeInsets.all(25),
                decoration: BoxDecoration(
                  border: Border(bottom: BorderSide(color: Colors.white.withValues(alpha: 0.05))),
                  gradient: RadialGradient(
                    center: Alignment.topCenter, radius: 2.0,
                    colors: [Colors.amber.withValues(alpha: 0.1), Colors.transparent],
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "ARSENAL",
                          style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w900, letterSpacing: 2.0),
                        ),
                        SizedBox(height: 5),
                        Text("Gestiona tu equipo y fortuna", style: TextStyle(color: Colors.grey, fontSize: 12)),
                      ],
                    ),
                    userAsync.when(
                      data: (user) => Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(color: Colors.blueAccent.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8), border: Border.all(color: Colors.blueAccent.withValues(alpha: 0.3))),
                            child: Row(
                              children: [
                                Icon(LucideIcons.package, color: Colors.blueAccent.withValues(alpha: 0.8), size: 16),
                                const SizedBox(width: 6),
                                Text("${user.chests}", style: const TextStyle(color: Colors.blueAccent, fontWeight: FontWeight.bold, fontSize: 14)),
                              ],
                            ),
                          ),
                          const SizedBox(width: 10),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(color: Colors.amber.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8), border: Border.all(color: Colors.amber.withValues(alpha: 0.3))),
                            child: Row(
                              children: [
                                const Icon(LucideIcons.coins, color: Colors.amber, size: 16),
                                const SizedBox(width: 6),
                                Text("${user.gold}", style: const TextStyle(color: Colors.amber, fontWeight: FontWeight.bold, fontSize: 14)),
                              ],
                            ),
                          ),
                        ],
                      ),
                      loading: () => const SizedBox.shrink(),
                      error: (e, s) => const SizedBox.shrink(),
                    ),
                  ],
                ),
              ),

              // =========================================================
              // PESTAÑAS (TABS)
              // =========================================================
              const TabBar(
                indicatorColor: Colors.amber,
                labelColor: Colors.amber,
                unselectedLabelColor: Colors.grey,
                tabs: [
                  Tab(icon: Icon(LucideIcons.store, size: 20), text: "MERCADO"),
                  Tab(icon: Icon(LucideIcons.backpack, size: 20), text: "INVENTARIO"),
                ],
              ),

              // =========================================================
              // VISTAS DE LAS PESTAÑAS
              // =========================================================
              Expanded(
                child: TabBarView(
                  children: [
                    // --- PESTAÑA 1: MERCADO (TIENDA CATEGORIZADA) ---
                    RefreshIndicator(
                      color: Colors.amber,
                      backgroundColor: const Color(0xFF1E1E1E),
                      onRefresh: () async {
                        ref.invalidate(shopProvider);
                        ref.invalidate(userProvider);
                      },
                      child: shopAsync.when(
                        data: (items) {
                          // LÓGICA DE CATEGORIZACIÓN MÁGICA
                          final consumables = items.where((i) => i.type == "CONSUMABLE").toList();
                          final weapons = items.where((i) => i.equipSlot == "WEAPON").toList();
                          final armors = items.where((i) => i.equipSlot == "HEAD" || i.equipSlot == "BODY").toList();
                          final accessories = items.where((i) => i.equipSlot == "ACCESSORY").toList();

                          return ListView(
                            physics: const AlwaysScrollableScrollPhysics(),
                            padding: const EdgeInsets.all(20),
                            children: [
                              if (consumables.isNotEmpty) ...[
                                const _CategoryHeader(title: "ALQUIMIA & CONSUMIBLES", icon: LucideIcons.flaskConical, color: Colors.redAccent),
                                ...consumables.map((item) => _ShopItemCard(item: item)),
                                const SizedBox(height: 15),
                              ],
                              if (weapons.isNotEmpty) ...[
                                const _CategoryHeader(title: "ARMERÍA MÍSTICA", icon: LucideIcons.swords, color: Colors.orangeAccent),
                                ...weapons.map((item) => _ShopItemCard(item: item)),
                                const SizedBox(height: 15),
                              ],
                              if (armors.isNotEmpty) ...[
                                const _CategoryHeader(title: "EQUIPO DE DEFENSA", icon: LucideIcons.shield, color: Colors.blueAccent),
                                ...armors.map((item) => _ShopItemCard(item: item)),
                                const SizedBox(height: 15),
                              ],
                              if (accessories.isNotEmpty) ...[
                                const _CategoryHeader(title: "ARTEFACTOS", icon: LucideIcons.gem, color: Colors.purpleAccent),
                                ...accessories.map((item) => _ShopItemCard(item: item)),
                                const SizedBox(height: 15),
                              ],
                              const SizedBox(height: 40), // Espacio al fondo
                            ],
                          );
                        },
                        loading: () => const Center(child: CircularProgressIndicator(color: Colors.amber)),
                        error: (err, stack) => Center(child: Text("Error al cargar la tienda: $err", style: const TextStyle(color: Colors.red))),
                      ),
                    ),

                    // --- PESTAÑA 2: INVENTARIO Y COFRES ---
                    RefreshIndicator(
                      color: Colors.blueAccent,
                      backgroundColor: const Color(0xFF1E1E1E),
                      onRefresh: () async {
                        ref.invalidate(inventoryProvider);
                        ref.invalidate(userProvider);
                      },
                      child: SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        child: Column(
                          children: [
                            // BOTÓN DE ABRIR COFRE (Aparece si hay cofres)
                            userAsync.whenData((user) {
                              if (user.chests > 0) {
                                return Padding(
                                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
                                  child: ElevatedButton(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.blueAccent.withValues(alpha: 0.15),
                                      foregroundColor: Colors.blueAccent,
                                      padding: const EdgeInsets.symmetric(vertical: 20),
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: Colors.blueAccent.withValues(alpha: 0.5))),
                                      elevation: 0,
                                    ),
                                    onPressed: () async {
                                      try {
                                        await ref.read(questRepositoryProvider).openChest();
                                        ref.invalidate(userProvider);
                                        ref.invalidate(inventoryProvider);
                                        if (context.mounted) {
                                          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("¡Cofre abierto con éxito!", style: TextStyle(fontWeight: FontWeight.bold)), backgroundColor: Colors.blueAccent));
                                        }
                                      } catch (e) {
                                        if (context.mounted) {
                                          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString().replaceAll('Exception: ', '')), backgroundColor: Colors.redAccent));
                                        }
                                      }
                                    },
                                    child: const Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Icon(LucideIcons.unlock, size: 24),
                                        SizedBox(width: 15),
                                        Text("ABRIR COFRE MISTERIOSO", style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, letterSpacing: 1.5)),
                                      ],
                                    ),
                                  ),
                                );
                              }
                              return const SizedBox.shrink();
                            }).value ?? const SizedBox.shrink(),

                            // LISTA DE INVENTARIO
                            inventoryAsync.when(
                              data: (inventory) {
                                if (inventory.isEmpty) {
                                  return const Padding(
                                    padding: EdgeInsets.all(40.0),
                                    child: Center(
                                      child: Column(
                                        children: [
                                          Icon(LucideIcons.ghost, color: Colors.grey, size: 40),
                                          SizedBox(height: 15),
                                          Text("Tu mochila está vacía.", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                                          SizedBox(height: 5),
                                          Text("Adquiere equipo en la tienda o forja misiones.", textAlign: TextAlign.center, style: TextStyle(color: Colors.grey, fontSize: 12)),
                                        ],
                                      ),
                                    ),
                                  );
                                }
                                return ListView.builder(
                                  shrinkWrap: true,
                                  physics: const NeverScrollableScrollPhysics(), // El scroll lo maneja el SingleChildScrollView
                                  padding: const EdgeInsets.all(20),
                                  itemCount: inventory.length,
                                  itemBuilder: (context, index) {
                                    return _InventoryItemCard(item: inventory[index]); 
                                  },
                                );
                              },
                              loading: () => const Center(child: Padding(padding: EdgeInsets.all(40), child: CircularProgressIndicator(color: Colors.blueAccent))),
                              error: (err, stack) => Center(child: Text("Error al cargar inventario: $err", style: const TextStyle(color: Colors.red))),
                            ),
                            const SizedBox(height: 50),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// =========================================================================
// WIDGET INTERNO: ENCABEZADO DE CATEGORÍA
// =========================================================================
class _CategoryHeader extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color;

  const _CategoryHeader({required this.title, required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16, top: 8),
      child: Row(
        children: [
          Icon(icon, color: color, size: 18),
          const SizedBox(width: 8),
          Text(
            title, 
            style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w900, letterSpacing: 2.0)
          ),
          const SizedBox(width: 15),
          // Línea divisoria elegante
          Expanded(
            child: Container(
              height: 1, 
              color: color.withValues(alpha: 0.3)
            )
          )
        ],
      ),
    );
  }
}

// =========================================================================
// WIDGET INTERNO: TARJETA DE LA TIENDA (DORADO FIJO)
// =========================================================================
class _ShopItemCard extends ConsumerWidget {
  final ShopItem item;
  const _ShopItemCard({required this.item});

  // ¡AQUÍ ESTÁ LA CORRECCIÓN! Agregamos WidgetRef ref al build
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
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: const Color(0xFF171717),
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
                Text(item.name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)),
                const SizedBox(height: 4),
                Text(item.description, style: TextStyle(color: Colors.grey.withValues(alpha: 0.8), fontSize: 11)),
                
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    if (item.statBonus != null)
                      Text(item.statBonus!, style: TextStyle(color: itemColor, fontSize: 10, fontWeight: FontWeight.bold)),
                    
                    if (item.requiredClass != null)
                      Container(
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
          
          // BOTÓN DE COMPRA: SIEMPRE DORADO
          OutlinedButton(
            style: OutlinedButton.styleFrom(
              backgroundColor: Colors.amber.withValues(alpha: 0.15),
              side: BorderSide(color: Colors.amber.withValues(alpha: 0.5)), 
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            onPressed: () async {
              try {
                // Ahora ref funciona perfectamente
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
                Text("${item.cost}", style: const TextStyle(color: Colors.amber, fontWeight: FontWeight.bold)), 
                const SizedBox(width: 6),
                const Icon(LucideIcons.coins, size: 14, color: Colors.amber), 
              ],
            ),
          )
        ],
      ),
    );
  }
}

// =========================================================================
// WIDGET INTERNO: TARJETA DE INVENTARIO
// =========================================================================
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
                
                const SizedBox(height: 4),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    if (item.statBonus != null)
                      Text(item.statBonus!, style: TextStyle(color: rarityColor, fontSize: 10, fontWeight: FontWeight.bold)),
                      
                    if (item.requiredClass != null)
                      Container(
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