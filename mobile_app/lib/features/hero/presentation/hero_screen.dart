import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:mobile_app/config/theme/app_theme.dart';
import 'package:mobile_app/features/dashboard/presentation/dashboard_screen.dart'; // Importo esto para usar mi userProvider y questRepositoryProvider
import 'package:mobile_app/main.dart'; // Para importar mi archetypeProvider

class HeroScreen extends ConsumerWidget {
  const HeroScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Observo mis estadísticas de usuario y mi clase actual
    final userAsync = ref.watch(userProvider);
    final currentArchetype = ref.watch(archetypeProvider);
    final theme = ThemeFactory.getTheme(currentArchetype);

    return SafeArea(
      child: userAsync.when(
        data: (user) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                
                // --- TÍTULO ---
                const Text(
                  "HOJA DE PERSONAJE", 
                  style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold, letterSpacing: 1.5)
                ),
                const SizedBox(height: 20),

                // --- TARJETA PRINCIPAL DEL HÉROE ---
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: theme.xpBarColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: theme.xpBarColor.withValues(alpha: 0.3)),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 80, height: 80,
                        decoration: BoxDecoration(
                          color: Colors.black, 
                          shape: BoxShape.circle, 
                          border: Border.all(color: theme.xpBarColor, width: 2)
                        ),
                        child: Icon(
                          currentArchetype == Archetype.warrior ? LucideIcons.sword : LucideIcons.zap, 
                          color: Colors.white, size: 40
                        ),
                      ),
                      const SizedBox(width: 20),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(user.username, style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
                            Text("NIVEL ${user.level} ${currentArchetype.name.toUpperCase()}", style: TextStyle(color: theme.xpBarColor, fontSize: 14, fontWeight: FontWeight.bold)),
                          ],
                        ),
                      )
                    ],
                  ),
                ),
                const SizedBox(height: 30),

                // --- GRID DE ATRIBUTOS ---
                const Text("ATRIBUTOS PRINCIPALES", style: TextStyle(color: Colors.grey, fontSize: 12, letterSpacing: 1.2)),
                const SizedBox(height: 15),
                
                Row(
                  children: [
                    // Tarjeta de Salud
                    Expanded(
                      child: _StatCard(
                        title: "SALUD VITAL", 
                        value: "${user.currentHp} / ${user.maxHp}", 
                        icon: LucideIcons.heart, 
                        color: theme.energyBarColor
                      )
                    ),
                    const SizedBox(width: 15),
                    // Tarjeta de Cofres
                    Expanded(
                      child: _StatCard(
                        title: "COFRES", 
                        value: "${user.chests}", 
                        icon: LucideIcons.package, 
                        color: Colors.amber
                      )
                    ),
                  ],
                ),
                const SizedBox(height: 15),
                // Tarjeta de Experiencia (Ancho completo)
                _StatCard(
                  title: "EXPERIENCIA ACUMULADA", 
                  value: "${user.currentXp} / ${user.maxXp} XP", 
                  icon: LucideIcons.star, 
                  color: theme.xpBarColor
                ),

                const SizedBox(height: 40),

                // --- SELECTOR DE CLASE ---
                const Text("FORJAR ARQUETIPO", style: TextStyle(color: Colors.grey, fontSize: 12, letterSpacing: 1.2)),
                const SizedBox(height: 15),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _ArchetypeSwitchButton(
                      label: "GUERRERO", 
                      icon: LucideIcons.sword, 
                      color: const Color(0xFFD32F2F),
                      onTap: () async {
                        try {
                          // 1. Aviso al servidor que ahora soy un tanque
                          await ref.read(questRepositoryProvider).changeArchetype("WARRIOR");
                          
                          // 2. PURGA ESTRICTA: Borro el caché y ESPERO la nueva data de Python
                          ref.invalidate(userProvider);
                          await ref.read(userProvider.future); 
                          
                          // 3. Solo cuando tengo la data real, cambio el color y tema
                          ref.read(archetypeProvider.notifier).state = Archetype.warrior;
                          
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                              content: Text("Arquetipo: GUERRERO (+150 HP, +Resistencia)"),
                              backgroundColor: Color(0xFFD32F2F),
                            ));
                          }
                        } catch(e) {
                          if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: $e")));
                        }
                      },
                    ),
                    _ArchetypeSwitchButton(
                      label: "MAGO", 
                      icon: LucideIcons.zap, 
                      color: const Color(0xFF2979FF),
                      onTap: () async {
                        try {
                          // 1. Aviso al servidor que ahora soy mago
                          await ref.read(questRepositoryProvider).changeArchetype("MAGE");
                          
                          // 2. PURGA ESTRICTA: Borro el caché y ESPERO la nueva data de Python
                          ref.invalidate(userProvider);
                          await ref.read(userProvider.future);
                          
                          // 3. Solo cuando tengo la data real, cambio el color y tema
                          ref.read(archetypeProvider.notifier).state = Archetype.mage;

                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                              content: Text("Arquetipo: MAGO (+20% EXP, +20% Oro)"),
                              backgroundColor: Color(0xFF2979FF),
                            ));
                          }
                        } catch(e) {
                          if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: $e")));
                        }
                      },
                    ),
                  ],
                )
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

// Widget interno para dibujar las cajas de estadísticas
class _StatCard extends StatelessWidget {
  final String title; 
  final String value; 
  final IconData icon; 
  final Color color;

  const _StatCard({required this.title, required this.value, required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05), 
        borderRadius: BorderRadius.circular(12), 
        border: Border.all(color: color.withValues(alpha: 0.2))
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 16), 
              const SizedBox(width: 8), 
              Text(title, style: const TextStyle(color: Colors.grey, fontSize: 12))
            ]
          ),
          const SizedBox(height: 10),
          Text(value, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}

// Botón selector de clase (reutilizado)
class _ArchetypeSwitchButton extends StatelessWidget {
  final String label; final IconData icon; final Color color; final VoidCallback onTap;
  const _ArchetypeSwitchButton({required this.label, required this.icon, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 20),
        decoration: BoxDecoration(
          border: Border.all(color: color), 
          borderRadius: BorderRadius.circular(8), 
          color: color.withValues(alpha: 0.1)
        ),
        child: Row(
          children: [
            Icon(icon, size: 20, color: color), 
            const SizedBox(width: 10), 
            Text(label, style: TextStyle(color: color, fontSize: 14, fontWeight: FontWeight.bold))
          ]
        ),
      ),
    );
  }
}