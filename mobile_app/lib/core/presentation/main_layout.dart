import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:mobile_app/features/dashboard/presentation/dashboard_screen.dart';
import 'package:mobile_app/features/hero/presentation/hero_screen.dart';
import 'package:mobile_app/features/loot/presentation/loot_screen.dart';
import 'package:mobile_app/features/clan/presentation/clan_screen.dart';

// Defino mi estado para recordar en qué pestaña estoy parado
final navigationIndexProvider = StateProvider<int>((ref) => 0);

class MainLayout extends ConsumerWidget {
  const MainLayout({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Observo en qué índice estoy actualmente
    final currentIndex = ref.watch(navigationIndexProvider);

    // =========================================================
    // LA VERDAD ABSOLUTA
    // Leemos su Arquetipo directamente de la base de datos.
    // =========================================================
    final userAsync = ref.watch(userProvider);
    final themeColor = userAsync.maybeWhen(
      data: (user) => user.archetype == "MAGE" ? Colors.blueAccent : Colors.amber,
      orElse: () => Colors.amber, 
    );

    // Lista de mis pantallas base
    final List<Widget> screens = [
      const DashboardScreen(), // Índice 0
      const LootScreen(),      // Índice 1
      const ClanScreen(),      // Índice 2
      const HeroScreen(),      // Índice 3
    ];

    return Scaffold(
      backgroundColor: Colors.black, // Fondo oscuro total
      // VUELVE EL BODY A PANTALLA COMPLETA
      body: screens[currentIndex],
      
      // BARRA INFERIOR A PANTALLA COMPLETA CON LÍMITE DE ANCHO EN EL CONTENIDO
      bottomNavigationBar: Container(
        height: 70, // Un poco más alta para monitores
        decoration: BoxDecoration(
          color: const Color(0xFF0A0A0A), 
          border: Border(
            top: BorderSide(color: Colors.white.withValues(alpha: 0.05), width: 1.5),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.8),
              blurRadius: 15,
              offset: const Offset(0, -5),
            )
          ],
        ),
        // Usamos Center y ConstrainedBox SOLO para los íconos, así no se separan demasiado
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600), // Mantiene los botones juntos en el centro
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _TacticalNavItem(icon: LucideIcons.layoutGrid, label: "MANDO", index: 0, currentIndex: currentIndex, activeThemeColor: themeColor, onTap: (i) => ref.read(navigationIndexProvider.notifier).state = i),
                _TacticalNavItem(icon: LucideIcons.package, label: "LOOT", index: 1, currentIndex: currentIndex, activeThemeColor: themeColor, onTap: (i) => ref.read(navigationIndexProvider.notifier).state = i),
                _TacticalNavItem(icon: LucideIcons.users, label: "CLAN", index: 2, currentIndex: currentIndex, activeThemeColor: themeColor, onTap: (i) => ref.read(navigationIndexProvider.notifier).state = i),
                _TacticalNavItem(icon: LucideIcons.user, label: "HÉROE", index: 3, currentIndex: currentIndex, activeThemeColor: themeColor, onTap: (i) => ref.read(navigationIndexProvider.notifier).state = i),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// =========================================================================
// WIDGET DEL ÍCONO TÁCTICO
// =========================================================================
class _TacticalNavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final int index;
  final int currentIndex;
  final Color activeThemeColor; 
  final Function(int) onTap;

  const _TacticalNavItem({
    required this.icon,
    required this.label,
    required this.index,
    required this.currentIndex,
    required this.activeThemeColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isSelected = currentIndex == index;
    final currentColor = isSelected ? activeThemeColor : Colors.grey.withValues(alpha: 0.4);

    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => onTap(index),
        child: Stack(
          alignment: Alignment.center,
          children: [
            // LÍNEA INDICADORA SUPERIOR
            Positioned(
              top: 0,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                curve: Curves.easeOutCubic,
                height: 3, // Más gruesa
                width: isSelected ? 50 : 0, // Más ancha
                decoration: BoxDecoration(
                  color: activeThemeColor, 
                  boxShadow: isSelected 
                    ? [BoxShadow(color: activeThemeColor, blurRadius: 10, spreadRadius: 1)] 
                    : [],
                ),
              ),
            ),
            
            // CONTENIDO (Ícono + Texto)
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  curve: Curves.easeOutCubic,
                  margin: EdgeInsets.only(top: isSelected ? 0 : 4), 
                  child: Icon(
                    icon, 
                    size: isSelected ? 24 : 22, // Íconos más grandes
                    color: currentColor, 
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  label, 
                  style: TextStyle(
                    color: currentColor, 
                    fontSize: 11, // Letra más legible
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                    letterSpacing: 1.5,
                  )
                ),
              ],
            ),

            // SUTIL RESPLANDOR DE FONDO
            if (isSelected)
              Positioned(
                top: 10,
                child: Container(
                  width: 50,
                  height: 35,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: activeThemeColor.withValues(alpha: 0.1), 
                        blurRadius: 20, 
                        spreadRadius: 8
                      )
                    ]
                  ),
                ),
              )
          ],
        ),
      ),
    );
  }
}