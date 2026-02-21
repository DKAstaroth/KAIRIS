import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:mobile_app/config/theme/app_theme.dart';
import 'package:mobile_app/main.dart'; // Importamos para acceder al provider del arquetipo

class HeroStatusCard extends ConsumerWidget {
  const HeroStatusCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // 1. Obtenemos el arquetipo actual para saber los colores
    final currentArchetype = ref.watch(archetypeProvider);
    final themeFactory = ThemeFactory.getTheme(currentArchetype);

    return Container(
      margin: const EdgeInsets.all(20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: themeFactory.energyBarColor.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          // FILA SUPERIOR: Avatar y Nivel
          Row(
            children: [
              // Avatar (Placeholder por ahora)
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: Colors.black,
                  shape: BoxShape.circle,
                  border: Border.all(color: themeFactory.xpBarColor, width: 2),
                ),
                child: Icon(
                  currentArchetype == Archetype.warrior 
                      ? LucideIcons.sword 
                      : LucideIcons.zap,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: 15),
              // Textos
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "JUAN PABLO", // Nombre del usuario (Hardcoded por ahora)
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.2,
                    ),
                  ),
                  Text(
                    "NIVEL 10 ${currentArchetype.name.toUpperCase()}",
                    style: TextStyle(
                      color: themeFactory.xpBarColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ],
          ),
          
          const SizedBox(height: 25),

          // BARRA DE ENERGÍA (HP)
          _RPGBar(
            label: "ENERGÍA VITAL",
            value: 0.7, // 70% de energía
            color: themeFactory.energyBarColor,
            icon: LucideIcons.heart,
          ),

          const SizedBox(height: 15),

          // BARRA DE EXPERIENCIA (XP)
          _RPGBar(
            label: "EXPERIENCIA",
            value: 0.45, // 45% de XP
            color: themeFactory.xpBarColor,
            icon: LucideIcons.star,
          ),
        ],
      ),
    );
  }
}

// Widget interno privado para dibujar las barras
class _RPGBar extends StatelessWidget {
  final String label;
  final double value; // 0.0 a 1.0
  final Color color;
  final IconData icon;

  const _RPGBar({
    required this.label,
    required this.value,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
            Text("${(value * 100).toInt()}%", style: TextStyle(fontSize: 12, color: color, fontWeight: FontWeight.bold)),
          ],
        ),
        const SizedBox(height: 5),
        // Contenedor de la barra
        SizedBox(
          height: 10,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(5),
            child: Stack(
              children: [
                // Fondo oscuro de la barra
                Container(color: Colors.grey.withValues(alpha: 0.2)),
                // La barra de progreso real
                FractionallySizedBox(
                  widthFactor: value,
                  child: Container(
                    decoration: BoxDecoration(
                      color: color,
                      boxShadow: [
                        BoxShadow(
                          color: color.withValues(alpha: 0.6),
                          blurRadius: 8,
                          offset: const Offset(0, 0),
                        )
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}