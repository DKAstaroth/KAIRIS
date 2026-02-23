import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:mobile_app/features/dashboard/presentation/dashboard_screen.dart';
import 'package:mobile_app/features/dashboard/data/quest_repository.dart';
import 'package:mobile_app/features/dashboard/domain/inventory_item_model.dart'; 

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

    final currentGold = userAsync.value?.gold ?? 0;

    final themeColor = userAsync.maybeWhen(
      data: (user) => user.archetype == "MAGE" ? Colors.blueAccent : Colors.amber,
      orElse: () => Colors.amber,
    );

    return DefaultTabController(
      length: 2, 
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // =========================================================
              // CABECERA FIJA SUPERIOR
              // =========================================================
              Container(
                padding: const EdgeInsets.all(20), 
                decoration: BoxDecoration(
                  border: Border(bottom: BorderSide(color: Colors.white.withValues(alpha: 0.05))),
                  gradient: RadialGradient(
                    center: Alignment.topCenter, radius: 2.0,
                    colors: [themeColor.withValues(alpha: 0.1), Colors.transparent],
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "ARSENAL",
                            style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w900, letterSpacing: 2.0),
                          ),
                          SizedBox(height: 4),
                          Text("Gestiona tu equipo", style: TextStyle(color: Colors.grey, fontSize: 11), overflow: TextOverflow.ellipsis),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10), 
                    userAsync.when(
                      data: (user) => Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6), 
                            decoration: BoxDecoration(color: Colors.blueAccent.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8), border: Border.all(color: Colors.blueAccent.withValues(alpha: 0.3))),
                            child: Row(
                              children: [
                                Icon(LucideIcons.package, color: Colors.blueAccent.withValues(alpha: 0.8), size: 14),
                                const SizedBox(width: 4),
                                Text("${user.chests}", style: const TextStyle(color: Colors.blueAccent, fontWeight: FontWeight.bold, fontSize: 12)),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                            decoration: BoxDecoration(color: Colors.amber.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8), border: Border.all(color: Colors.amber.withValues(alpha: 0.3))),
                            child: Row(
                              children: [
                                const Icon(LucideIcons.coins, color: Colors.amber, size: 14),
                                const SizedBox(width: 4),
                                Text("${user.gold}", style: const TextStyle(color: Colors.amber, fontWeight: FontWeight.bold, fontSize: 12)),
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
              // PESTAÑAS (TABS) IGUALADAS AL DISEÑO DEL CLAN
              // =========================================================
              Container(
                color: Colors.black, // Fondo oscuro para que resalte la línea
                child: TabBar(
                  indicatorColor: themeColor,
                  indicatorWeight: 3, // Línea indicadora más gruesa
                  labelColor: themeColor,
                  unselectedLabelColor: Colors.grey,
                  dividerColor: Colors.white.withValues(alpha: 0.15), // LA LÍNEA BLANCA/GRIS
                  splashFactory: NoSplash.splashFactory, 
                  overlayColor: MaterialStateProperty.all(Colors.transparent),
                  labelStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w900, letterSpacing: 1), // Fuente gruesa
                  tabs: const [
                    Tab(icon: Icon(LucideIcons.store, size: 20), text: "MERCADO"),
                    Tab(icon: Icon(LucideIcons.backpack, size: 20), text: "INVENTARIO"),
                  ],
                ),
              ),

              // =========================================================
              // VISTAS DE LAS PESTAÑAS
              // =========================================================
              Expanded(
                child: TabBarView(
                  children: [
                    // --- PESTAÑA 1: MERCADO ---
                    RefreshIndicator(
                      color: themeColor,
                      backgroundColor: const Color(0xFF1E1E1E),
                      onRefresh: () async {
                        ref.invalidate(shopProvider);
                        ref.invalidate(userProvider);
                      },
                      child: shopAsync.when(
                        data: (items) {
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
                                ...consumables.map((item) => _buildShopCard(context, ref, item, currentGold, LucideIcons.flaskConical, Colors.redAccent)),
                                const SizedBox(height: 15),
                              ],
                              if (weapons.isNotEmpty) ...[
                                const _CategoryHeader(title: "ARMERÍA MÍSTICA", icon: LucideIcons.swords, color: Colors.orangeAccent),
                                ...weapons.map((item) => _buildShopCard(context, ref, item, currentGold, LucideIcons.swords, Colors.orangeAccent)),
                                const SizedBox(height: 15),
                              ],
                              if (armors.isNotEmpty) ...[
                                const _CategoryHeader(title: "EQUIPO DE DEFENSA", icon: LucideIcons.shield, color: Colors.blueAccent),
                                ...armors.map((item) => _buildShopCard(context, ref, item, currentGold, LucideIcons.shield, Colors.blueAccent)),
                                const SizedBox(height: 15),
                              ],
                              if (accessories.isNotEmpty) ...[
                                const _CategoryHeader(title: "ARTEFACTOS", icon: LucideIcons.gem, color: Colors.purpleAccent),
                                ...accessories.map((item) => _buildShopCard(context, ref, item, currentGold, LucideIcons.gem, Colors.purpleAccent)),
                                const SizedBox(height: 15),
                              ],
                              const SizedBox(height: 40), 
                            ],
                          );
                        },
                        loading: () => Center(child: CircularProgressIndicator(color: themeColor)),
                        error: (err, stack) => Center(child: Text("Error al cargar la tienda: $err", style: const TextStyle(color: Colors.red))),
                      ),
                    ),

                    // --- PESTAÑA 2: INVENTARIO ---
                    RefreshIndicator(
                      color: themeColor,
                      backgroundColor: const Color(0xFF1E1E1E),
                      onRefresh: () async {
                        ref.invalidate(inventoryProvider);
                        ref.invalidate(userProvider);
                      },
                      child: SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        child: Column(
                          children: [
                            userAsync.whenData((user) {
                              if (user.chests > 0) {
                                return Padding(
                                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
                                  child: ElevatedButton(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: themeColor.withValues(alpha: 0.15),
                                      foregroundColor: themeColor,
                                      padding: const EdgeInsets.symmetric(vertical: 20),
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: themeColor.withValues(alpha: 0.5))),
                                      elevation: 0,
                                    ),
                                    onPressed: () async {
                                      try {
                                        await ref.read(questRepositoryProvider).openChest();
                                        ref.invalidate(userProvider);
                                        ref.invalidate(inventoryProvider);
                                        if (context.mounted) {
                                          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: const Text("¡Cofre abierto con éxito!", style: TextStyle(fontWeight: FontWeight.bold)), backgroundColor: themeColor));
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
                                  physics: const NeverScrollableScrollPhysics(),
                                  padding: const EdgeInsets.all(20),
                                  itemCount: inventory.length,
                                  itemBuilder: (context, index) {
                                    return _InventoryItemCard(item: inventory[index]); 
                                  },
                                );
                              },
                              loading: () => Center(child: Padding(padding: const EdgeInsets.all(40), child: CircularProgressIndicator(color: themeColor))),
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

  Widget _buildShopCard(BuildContext context, WidgetRef ref, ShopItem item, int currentGold, IconData icon, Color color) {
    return _ShopItemCard(
      title: item.name.toUpperCase(),
      description: item.description,
      cost: item.cost,
      currentGold: currentGold,
      icon: icon,
      color: color,
      statBonus: item.statBonus,
      requiredClass: item.requiredClass,
      onBuy: () async {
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
    );
  }
}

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

class _ShopItemCard extends StatelessWidget {
  final String title;
  final String description;
  final int cost;
  final int currentGold;
  final IconData icon;
  final Color color;
  final String? statBonus;
  final String? requiredClass;
  final VoidCallback onBuy;

  const _ShopItemCard({
    super.key,
    required this.title, required this.description, required this.cost, required this.currentGold,
    required this.icon, required this.color, required this.onBuy,
    this.statBonus, this.requiredClass,
  });

  @override
  Widget build(BuildContext context) {
    bool canAfford = currentGold >= cost;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(15), 
      decoration: BoxDecoration(
        color: const Color(0xFF141414),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: canAfford ? color.withValues(alpha: 0.3) : Colors.white.withValues(alpha: 0.05)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(10)),
                child: Icon(icon, color: color, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 12, letterSpacing: 1)),
                    const SizedBox(height: 4),
                    Text(description, style: TextStyle(color: Colors.grey.shade400, fontSize: 10, height: 1.3)),
                    
                    if (statBonus != null || requiredClass != null) ...[
                       const SizedBox(height: 8),
                       Wrap(
                        spacing: 6, runSpacing: 4,
                        children: [
                          if (statBonus != null)
                            Text(statBonus!, style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold)),
                          if (requiredClass != null)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: requiredClass == "WARRIOR" ? Colors.red.withValues(alpha: 0.1) : Colors.blue.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(4),
                                border: Border.all(color: requiredClass == "WARRIOR" ? Colors.red.withValues(alpha: 0.5) : Colors.blue.withValues(alpha: 0.5))
                              ),
                              child: Text(
                                requiredClass == "WARRIOR" ? "SOLO GUERRERO" : "SOLO MAGO",
                                style: TextStyle(
                                  color: requiredClass == "WARRIOR" ? Colors.redAccent : Colors.blueAccent, 
                                  fontSize: 8, fontWeight: FontWeight.bold, letterSpacing: 1
                                ),
                              ),
                            )
                        ],
                      )
                    ]
                  ],
                ),
              )
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Text("COSTO: ", style: TextStyle(color: Colors.grey, fontSize: 9, fontWeight: FontWeight.bold)),
                  Icon(LucideIcons.coins, color: canAfford ? Colors.amber : Colors.red, size: 12),
                  const SizedBox(width: 4),
                  Text("$cost", style: TextStyle(color: canAfford ? Colors.amber : Colors.red, fontWeight: FontWeight.bold, fontSize: 12)),
                ],
              ),
              SizedBox(
                height: 32, 
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    backgroundColor: canAfford ? color.withValues(alpha: 0.2) : Colors.grey.withValues(alpha: 0.1),
                    foregroundColor: canAfford ? color : Colors.grey,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8), 
                      side: BorderSide(color: canAfford ? color.withValues(alpha: 0.5) : Colors.transparent)
                    ),
                  ),
                  onPressed: canAfford ? onBuy : null,
                  child: Text(canAfford ? "ADQUIRIR" : "SIN FONDOS", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 9)),
                ),
              )
            ],
          )
        ],
      ),
    );
  }
}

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