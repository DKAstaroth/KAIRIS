import 'package:animate_do/animate_do.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';
// Borré el import de app_theme.dart porque ya no lo usamos aquí
import 'package:mobile_app/config/theme/app_theme.dart';
import 'package:mobile_app/features/incubator/domain/chest_model.dart';
import 'package:mobile_app/main.dart';

class IncubatorChestWidget extends ConsumerWidget {
  final Chest chest;
  final VoidCallback onTap;

  const IncubatorChestWidget({
    super.key,
    required this.chest,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentArchetype = ref.watch(archetypeProvider);
    // CORRECCIÓN 1: Borramos la línea de 'themeFactory' que no se usaba.

    // Color del brillo según el estado
    Color glowColor;
    IconData icon;
    String statusText;

    switch (chest.state) {
      case ChestState.golden:
        glowColor = const Color(0xFFFFD700); // Dorado
        icon = LucideIcons.boxSelect; // Caja abierta/lista
        statusText = "LISTO PARA ABRIR";
        break;
      case ChestState.cracked:
        glowColor = const Color(0xFFFF9800); // Naranja
        icon = LucideIcons.box;
        statusText = "MADURANDO...";
        break;
      // CORRECCIÓN 2: Quitamos 'default' y dejamos solo el caso explícito
      case ChestState.stone:
        glowColor = const Color(0xFF9E9E9E); // Gris piedra
        icon = LucideIcons.box; // Caja cerrada
        statusText = "INCUBANDO (FRÍO)";
        break;
    }

    // Si somos MAGOS, el brillo cambia a CIAN/VIOLETA
    if (currentArchetype == Archetype.mage) {
       if (chest.state == ChestState.golden) glowColor = const Color(0xFF00E5FF);
       if (chest.state == ChestState.stone) glowColor = const Color(0xFF2979FF);
    }

    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Animación de "Respiración" (Pulse)
          Pulse(
            infinite: true, // Que nunca pare de latir
            duration: const Duration(seconds: 3),
            child: Container(
              width: 180,
              height: 180,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                // Efecto de brillo exterior (Glow)
                boxShadow: [
                  BoxShadow(
                    color: glowColor.withValues(alpha: 0.4),
                    blurRadius: 40,
                    spreadRadius: 10,
                  )
                ],
                gradient: RadialGradient(
                  colors: [
                    glowColor.withValues(alpha: 0.2),
                    Colors.black.withValues(alpha: 0.8),
                  ],
                ),
                border: Border.all(color: glowColor, width: 2),
              ),
              child: Icon(
                icon,
                size: 80,
                color: glowColor,
              ),
            ),
          ),
          
          const SizedBox(height: 40),
          
          // Texto de estado
          Text(
            statusText,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: glowColor,
              fontWeight: FontWeight.bold,
              letterSpacing: 2.0,
            ),
          ),
          
          const SizedBox(height: 10),
          
          if (!chest.isReady)
            Text(
              "Espera a la noche para obtener recompensas x2",
              style: TextStyle(color: Colors.grey.shade500, fontSize: 12),
            ),
        ],
      ),
    );
  }
}