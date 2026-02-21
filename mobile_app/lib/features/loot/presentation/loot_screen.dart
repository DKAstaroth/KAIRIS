import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:mobile_app/features/dashboard/presentation/dashboard_screen.dart';

// --- MIS PROVEEDORES DE DATOS ---
// Consulto mi inventario al servidor
final inventoryProvider = FutureProvider((ref) async {
  return ref.read(questRepositoryProvider).fetchInventory();
});

// Consulto el catálogo de la tienda al servidor
final shopProvider = FutureProvider((ref) async {
  return ref.read(questRepositoryProvider).fetchShopItems();
});

class LootScreen extends ConsumerWidget {
  const LootScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Observo mis datos en tiempo real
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
                          // Mis Cofres
                          Icon(LucideIcons.package, color: Colors.blueAccent.withValues(alpha: 0.8), size: 18),
                          const SizedBox(width: 5),
                          Text("${user.chests}", style: const TextStyle(color: Colors.blueAccent, fontWeight: FontWeight.bold)),
                          const SizedBox(width: 15),
                          // Mi Oro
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
                    // Mi botón para abrir cofres RNG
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
                              // Intento abrir un cofre en el backend
                              await ref.read(questRepositoryProvider).openChest();
                              // Si funciona, actualizo mis contadores y mi inventario
                              ref.refresh(userProvider);
                              ref.refresh(inventoryProvider);
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("¡Cofre abierto con éxito!")));
                              }
                            } catch (e) {
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: $e")));
                              }
                            }
                          },
                        )
                      : const SizedBox.shrink()
                    ).value ?? const SizedBox.shrink(),
                  ],
                ),
              ),

              // Pinto los items que ya me pertenecen
              inventoryAsync.when(
                data: (inventory) {
                  if (inventory.isEmpty) {
                    return const Center(
                      child: Padding(
                        padding: EdgeInsets.all(40.0),
                        child: Text("Tu inventario está vacío. Completa misiones difíciles para ganar cofres o compra en la tienda.", textAlign: TextAlign.center, style: TextStyle(color: Colors.grey)),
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
                      // Le doy un color distinto según la rareza de mi item
                      Color rarityColor = Colors.grey;
                      if (invItem.rarity == "RARE") rarityColor = Colors.blueAccent;
                      if (invItem.rarity == "EPIC") rarityColor = Colors.purpleAccent;
                      if (invItem.rarity == "COSMETIC") rarityColor = Colors.amber;

                      return Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(15),
                        decoration: BoxDecoration(
                          color: rarityColor.withValues(alpha: 0.05),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: rarityColor.withValues(alpha: 0.3)),
                        ),
                        child: Row(
                          children: [
                            Icon(LucideIcons.award, color: rarityColor),
                            const SizedBox(width: 15),
                            Expanded(child: Text(invItem.name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
                            Text(invItem.rarity, style: TextStyle(color: rarityColor, fontSize: 10, fontWeight: FontWeight.bold)),
                          ],
                        ),
                      );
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
  final dynamic item;
  const _ShopItemCard({required this.item});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E1E),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.amber.withValues(alpha: 0.1)),
      ),
      child: Row(
        children: [
          // Icono dinámico según el tipo de artículo que estoy vendiendo
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: Colors.black, shape: BoxShape.circle, border: Border.all(color: Colors.amber.withValues(alpha: 0.5))),
            child: Icon(
              item.type == "CONSUMABLE" ? LucideIcons.flaskConical : 
              item.type == "COSMETIC" ? LucideIcons.crown : LucideIcons.ticket,
              color: Colors.amber, size: 20,
            ),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 4),
                Text(item.description, style: TextStyle(color: Colors.grey.withValues(alpha: 0.8), fontSize: 12)),
              ],
            ),
          ),
          const SizedBox(width: 10),
          
          // Mi botón de compra
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.amber.withValues(alpha: 0.2),
              foregroundColor: Colors.amber,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              elevation: 0,
            ),
            onPressed: () async {
              try {
                // Ejecuto la compra en el backend enviando el ID del artículo
                final msg = await ref.read(questRepositoryProvider).buyItem(item.id);
                
                // Refresco toda mi interfaz para ver mis nuevos datos
                ref.refresh(userProvider);
                ref.refresh(inventoryProvider);
                
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                    content: Text(msg, style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
                    backgroundColor: Colors.amber,
                  ));
                }
              } catch (e) {
                // Si no tengo dinero o falla la conexión, aviso
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                    content: Text("$e", style: const TextStyle(color: Colors.white)),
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