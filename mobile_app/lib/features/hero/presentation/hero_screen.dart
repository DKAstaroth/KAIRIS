import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:mobile_app/config/theme/app_theme.dart';
import 'package:mobile_app/features/dashboard/presentation/dashboard_screen.dart'; 
import 'package:mobile_app/features/dashboard/data/quest_repository.dart';
import 'package:mobile_app/features/dashboard/domain/inventory_item_model.dart';
import 'package:mobile_app/features/loot/presentation/loot_screen.dart'; 
import 'package:mobile_app/main.dart'; 

class HeroScreen extends ConsumerWidget {
  const HeroScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userAsync = ref.watch(userProvider);
    final currentArchetype = ref.watch(archetypeProvider);
    final theme = ThemeFactory.getTheme(currentArchetype);
    final inventoryAsync = ref.watch(inventoryProvider); 

    final accentColor = theme.xpBarColor;

    return SafeArea(
      child: userAsync.when(
        data: (user) {
          List<InventoryItem> myEquipment = [];
          InventoryItem? equippedHead;
          InventoryItem? equippedBody;
          InventoryItem? equippedWeapon;
          InventoryItem? equippedAccessory;

          inventoryAsync.whenData((inv) {
            myEquipment = inv.where((i) => i.itemType == "EQUIPMENT").toList();
            
            final headItems = inv.where((i) => i.isEquipped && i.equipSlot == "HEAD");
            if (headItems.isNotEmpty) equippedHead = headItems.first;

            final bodyItems = inv.where((i) => i.isEquipped && i.equipSlot == "BODY");
            if (bodyItems.isNotEmpty) equippedBody = bodyItems.first;

            final weaponItems = inv.where((i) => i.isEquipped && i.equipSlot == "WEAPON");
            if (weaponItems.isNotEmpty) equippedWeapon = weaponItems.first;

            final accItems = inv.where((i) => i.isEquipped && i.equipSlot == "ACCESSORY");
            if (accItems.isNotEmpty) equippedAccessory = accItems.first;
          });

          return SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 25.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                
                // --- CABECERA ---
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(user.username.toUpperCase(), style: const TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w900, letterSpacing: 1.2)),
                        const SizedBox(height: 5),
                        Row(
                          children: [
                            Icon(currentArchetype == Archetype.warrior ? LucideIcons.sword : LucideIcons.zap, color: accentColor, size: 16),
                            const SizedBox(width: 8),
                            Text("NIVEL ${user.level} ${currentArchetype.name.toUpperCase()}", style: TextStyle(color: accentColor, fontSize: 14, fontWeight: FontWeight.bold, letterSpacing: 2)),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 25),

                // --- BARRA DE RECURSOS ---
                Container(
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [const Color(0xFF252525), const Color(0xFF1A1A1A).withValues(alpha: 0.8)]
                    ),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
                    boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.3), blurRadius: 20, offset: const Offset(0, 10))]
                  ),
                  child: Row(
                    children: [
                      Expanded(child: _ResourceBadgePremium(icon: LucideIcons.star, label: "XP ACTUAL", value: "${user.currentXp}/${user.maxXp}", color: accentColor)),
                      Container(width: 1, height: 40, color: Colors.white.withValues(alpha: 0.1)),
                      Expanded(child: _ResourceBadgePremium(icon: LucideIcons.coins, label: "TESORO", value: "${user.gold}", color: Colors.amber)),
                      Container(width: 1, height: 40, color: Colors.white.withValues(alpha: 0.1)), 
                      Expanded(child: _ResourceBadgePremium(icon: LucideIcons.package, label: "COFRES", value: "${user.chests}", color: Colors.blueAccent)),
                    ],
                  ),
                ),
                const SizedBox(height: 35),

                // --- LA FORJA CIBERNÉTICA ---
                Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      height: 400,
                      decoration: BoxDecoration(
                        color: const Color(0xFF121212),
                        borderRadius: BorderRadius.circular(30),
                        border: Border.all(color: accentColor.withValues(alpha: 0.3), width: 1.5),
                        boxShadow: [
                          BoxShadow(color: accentColor.withValues(alpha: 0.15), blurRadius: 50, spreadRadius: -10),
                          BoxShadow(color: Colors.black.withValues(alpha: 0.5), blurRadius: 30), 
                        ],
                        gradient: RadialGradient(
                          center: Alignment.center,
                          radius: 1.2,
                          colors: [accentColor.withValues(alpha: 0.1), const Color(0xFF121212)],
                          stops: const [0.0, 0.7]
                        )
                      ),
                    ),

                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 10),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          // ESTADÍSTICAS REALES
                          Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _StatBarPremium(icon: LucideIcons.heart, label: "VIDA", value: "${user.currentHp}", maxValue: user.maxHp, color: theme.energyBarColor),
                              const SizedBox(height: 20),
                              _StatBarPremium(icon: LucideIcons.sword, label: "FUE", value: "${user.strength}", color: Colors.orangeAccent),
                              const SizedBox(height: 15),
                              _StatBarPremium(icon: LucideIcons.book, label: "INT", value: "${user.intelligence}", color: Colors.blueAccent),
                              const SizedBox(height: 15),
                              _StatBarPremium(icon: LucideIcons.zap, label: "AGI", value: "${user.agility}", color: Colors.greenAccent),
                              const SizedBox(height: 15),
                              _StatBarPremium(icon: LucideIcons.shield, label: "VOL", value: "${user.willpower}", color: Colors.purpleAccent),
                            ],
                          ),

                          // MANIQUÍ
                          _HolographicMannequin(
                            auraColor: accentColor,
                            hasHead: equippedHead != null,       
                            hasBody: equippedBody != null,       
                            hasArms: equippedWeapon != null,     
                            hasLegs: equippedAccessory != null,  
                          ),

                          // RANURAS DE EQUIPAMIENTO
                          Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              _EquipSlotPremium(icon: LucideIcons.crown, label: "CABEZA", auraColor: accentColor, item: equippedHead),
                              const SizedBox(height: 20),
                              _EquipSlotPremium(icon: LucideIcons.shield, label: "PECHO", auraColor: accentColor, item: equippedBody),
                              const SizedBox(height: 20),
                              _EquipSlotPremium(icon: LucideIcons.swords, label: "BRAZOS", auraColor: accentColor, item: equippedWeapon),
                              const SizedBox(height: 20),
                              _EquipSlotPremium(icon: LucideIcons.gem, label: "PIERNAS", auraColor: accentColor, item: equippedAccessory),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                
                const SizedBox(height: 40),

                // --- ARMERÍA PERSONAL ---
                const Center(child: Text("— ARMERÍA PERSONAL —", style: TextStyle(color: Colors.grey, fontSize: 10, letterSpacing: 3, fontWeight: FontWeight.bold))),
                const SizedBox(height: 15),
                
                if (myEquipment.isEmpty)
                  const Center(child: Text("Aún no posees equipo. ¡Visita el Mercado!", style: TextStyle(color: Colors.grey, fontSize: 12)))
                else
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: myEquipment.length,
                    itemBuilder: (context, index) {
                      final eq = myEquipment[index];
                      return _ArmoryItemCard(
                        item: eq, 
                        onToggle: () async {
                          try {
                            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Forjando..."), duration: Duration(milliseconds: 500)));
                            await ref.read(questRepositoryProvider).toggleEquipItem(eq.id);
                            ref.invalidate(userProvider);
                            ref.invalidate(inventoryProvider);
                          } catch (e) {
                            // Corrección del warning azul (async gaps)
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                                content: Text(e.toString().replaceAll('Exception: ', '')), 
                                backgroundColor: Colors.redAccent
                              ));
                            }
                          }
                        }
                      );
                    },
                  ),

                const SizedBox(height: 40),

                // --- SELECTORES DE CLASE ---
                const Center(child: Text("— SINTONIZAR ARQUETIPO —", style: TextStyle(color: Colors.grey, fontSize: 10, letterSpacing: 3, fontWeight: FontWeight.bold))),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _ArchetypeSwitchButtonPremium(
                      label: "GUERRERO", icon: LucideIcons.sword, color: const Color(0xFFD32F2F), isSelected: currentArchetype == Archetype.warrior,
                      onTap: () async {
                        try {
                          await ref.read(questRepositoryProvider).changeArchetype("WARRIOR");
                          ref.invalidate(userProvider);
                          ref.invalidate(inventoryProvider); 
                          await ref.read(userProvider.future); 
                          ref.read(archetypeProvider.notifier).state = Archetype.warrior;
                        } catch(e) {}
                      },
                    ),
                    const SizedBox(width: 15),
                    _ArchetypeSwitchButtonPremium(
                      label: "MAGO", icon: LucideIcons.zap, color: const Color(0xFF2979FF), isSelected: currentArchetype == Archetype.mage,
                      onTap: () async {
                        try {
                          await ref.read(questRepositoryProvider).changeArchetype("MAGE");
                          ref.invalidate(userProvider);
                          ref.invalidate(inventoryProvider); 
                          await ref.read(userProvider.future);
                          ref.read(archetypeProvider.notifier).state = Archetype.mage;
                        } catch(e) {}
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 50),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text("Error de lectura: $err", style: const TextStyle(color: Colors.red))),
      ),
    );
  }
}

// =========================================================================
// WIDGET INTERNO: EL MANIQUÍ MATEADO
// =========================================================================
class _HolographicMannequin extends StatelessWidget {
  final Color auraColor;
  final bool hasHead;
  final bool hasBody;
  final bool hasArms;
  final bool hasLegs;

  const _HolographicMannequin({
    required this.auraColor, 
    required this.hasHead, 
    required this.hasBody, 
    required this.hasArms, 
    required this.hasLegs
  });

  BoxDecoration _wireframeStyle(bool isCircle, bool isEquipped, [double radius = 12]) {
    return BoxDecoration(
      color: isEquipped ? auraColor.withValues(alpha: 0.3) : auraColor.withValues(alpha: 0.05), 
      border: Border.all(color: isEquipped ? Colors.white : auraColor.withValues(alpha: 0.6), width: isEquipped ? 2.5 : 1.5), 
      boxShadow: [BoxShadow(color: isEquipped ? auraColor.withValues(alpha: 0.8) : auraColor.withValues(alpha: 0.2), blurRadius: isEquipped ? 20 : 10, spreadRadius: 1)],
      shape: isCircle ? BoxShape.circle : BoxShape.rectangle,
      borderRadius: isCircle ? null : BorderRadius.circular(radius),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 140,
      height: 300,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 2, height: 280,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter, end: Alignment.bottomCenter,
                colors: [Colors.transparent, auraColor, Colors.transparent]
              )
            ),
          ),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(width: 50, height: 50, decoration: _wireframeStyle(true, hasHead)),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(width: 18, height: 70, decoration: _wireframeStyle(false, hasArms)), 
                  const SizedBox(width: 8),
                  Container(width: 60, height: 90, decoration: _wireframeStyle(false, hasBody, 18)), 
                  const SizedBox(width: 8),
                  Container(width: 18, height: 70, decoration: _wireframeStyle(false, hasArms)), 
                ],
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(width: 24, height: 80, decoration: _wireframeStyle(false, hasLegs)),
                  const SizedBox(width: 12),
                  Container(width: 24, height: 80, decoration: _wireframeStyle(false, hasLegs)),
                ],
              )
            ],
          ),
        ],
      ),
    );
  }
}

// =========================================================================
// WIDGETS AUXILIARES
// =========================================================================
class _ArmoryItemCard extends StatelessWidget {
  final InventoryItem item;
  final VoidCallback onToggle;

  const _ArmoryItemCard({required this.item, required this.onToggle});

  @override
  Widget build(BuildContext context) {
    Color itemColor = item.isEquipped ? Colors.greenAccent : Colors.grey;
    IconData itemIcon = item.equipSlot == "WEAPON" ? LucideIcons.swords : (item.equipSlot == "HEAD" ? LucideIcons.crown : (item.equipSlot == "BODY" ? LucideIcons.shield : LucideIcons.gem));

    return InkWell(
      onTap: onToggle,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: item.isEquipped ? Colors.greenAccent.withValues(alpha: 0.1) : const Color(0xFF1E1E1E),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: item.isEquipped ? Colors.greenAccent : Colors.white.withValues(alpha: 0.1), width: item.isEquipped ? 2 : 1),
        ),
        child: Row(
          children: [
            Icon(itemIcon, color: itemColor, size: 24),
            const SizedBox(width: 15),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.name, style: TextStyle(color: item.isEquipped ? Colors.white : Colors.grey.shade300, fontWeight: FontWeight.bold)),
                  
                  Row(
                    children: [
                      if (item.statBonus != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 4, right: 8),
                          child: Text(item.statBonus!, style: TextStyle(color: itemColor, fontSize: 10, fontWeight: FontWeight.bold)),
                        ),
                      if (item.requiredClass != null)
                        Container(
                          margin: const EdgeInsets.only(top: 4),
                          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                          decoration: BoxDecoration(
                            color: item.requiredClass == "WARRIOR" ? Colors.red.withValues(alpha: 0.1) : Colors.blue.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(4),
                            border: Border.all(color: item.requiredClass == "WARRIOR" ? Colors.red.withValues(alpha: 0.5) : Colors.blue.withValues(alpha: 0.5))
                          ),
                          child: Text(
                            item.requiredClass == "WARRIOR" ? "GUERRERO" : "MAGO",
                            style: TextStyle(
                              color: item.requiredClass == "WARRIOR" ? Colors.redAccent : Colors.blueAccent, 
                              fontSize: 7, fontWeight: FontWeight.bold, letterSpacing: 1
                            ),
                          ),
                        )
                    ],
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: item.isEquipped ? Colors.greenAccent : Colors.white.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8)
              ),
              child: Text(
                item.isEquipped ? "EQUIPADO" : "EQUIPAR", 
                style: TextStyle(color: item.isEquipped ? Colors.black : Colors.white, fontSize: 10, fontWeight: FontWeight.bold)
              ),
            )
          ],
        ),
      ),
    );
  }
}

class _EquipSlotPremium extends StatelessWidget {
  final IconData icon; final String label; final Color auraColor; final InventoryItem? item;
  const _EquipSlotPremium({required this.icon, required this.label, required this.auraColor, this.item});

  @override
  Widget build(BuildContext context) {
    bool isEquipped = item != null;

    return Container(
      width: 55, height: 55,
      decoration: BoxDecoration(
        color: isEquipped ? auraColor.withValues(alpha: 0.2) : const Color(0xFF1A1A1A),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: isEquipped ? auraColor : auraColor.withValues(alpha: 0.3), width: isEquipped ? 2 : 1.5),
        boxShadow: isEquipped ? [BoxShadow(color: auraColor.withValues(alpha: 0.3), blurRadius: 10)] : [] 
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(isEquipped ? LucideIcons.checkCircle2 : icon, color: isEquipped ? Colors.white : auraColor.withValues(alpha: 0.4), size: 20),
          const SizedBox(height: 2),
          if (isEquipped && item!.statBonus != null)
             Text(item!.statBonus!.split(" ")[0], style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold))
        ],
      ),
    );
  }
}

class _ResourceBadgePremium extends StatelessWidget {
  final IconData icon; final String label; final String value; final Color color;
  const _ResourceBadgePremium({required this.icon, required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(height: 6),
        Text(value, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 15)),
        const SizedBox(height: 2),
        Text(label, style: TextStyle(color: Colors.grey.shade500, fontWeight: FontWeight.bold, fontSize: 9, letterSpacing: 1)),
      ],
    );
  }
}

class _StatBarPremium extends StatelessWidget {
  final IconData icon; final String label; final String value; final int? maxValue; final Color color;
  const _StatBarPremium({required this.icon, required this.label, required this.value, this.maxValue, required this.color});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
          child: Icon(icon, color: color, size: 14),
        ),
        const SizedBox(width: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: TextStyle(color: Colors.grey.shade500, fontSize: 8, fontWeight: FontWeight.bold, letterSpacing: 1)),
            Text(value, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
            if (maxValue != null) 
               Container(
                 margin: const EdgeInsets.only(top: 2),
                 width: 40, height: 3,
                 decoration: BoxDecoration(color: Colors.grey.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(2)),
                 alignment: Alignment.centerLeft,
                 child: Container(
                   width: 40 * (int.parse(value) / maxValue!),
                   decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(2)),
                 ),
               )
          ],
        ),
      ],
    );
  }
}

class _ArchetypeSwitchButtonPremium extends StatelessWidget {
  final String label; final IconData icon; final Color color; final bool isSelected; final VoidCallback onTap;
  const _ArchetypeSwitchButtonPremium({required this.label, required this.icon, required this.color, required this.isSelected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          padding: const EdgeInsets.symmetric(vertical: 18),
          decoration: BoxDecoration(
            color: isSelected ? color.withValues(alpha: 0.2) : const Color(0xFF1A1A1A),
            border: Border.all(color: isSelected ? color : Colors.white.withValues(alpha: 0.05), width: isSelected ? 2 : 1),
            borderRadius: BorderRadius.circular(12),
            boxShadow: isSelected ? [BoxShadow(color: color.withValues(alpha: 0.3), blurRadius: 15)] : []
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 22, color: isSelected ? color : Colors.grey), 
              const SizedBox(width: 10), 
              Text(label, style: TextStyle(color: isSelected ? color : Colors.grey, fontSize: 14, fontWeight: FontWeight.bold, letterSpacing: 1))
            ],
          ),
        ),
      ),
    );
  }
}