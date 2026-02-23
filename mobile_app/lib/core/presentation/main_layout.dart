import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:mobile_app/features/dashboard/presentation/dashboard_screen.dart'; // De aquí leemos su perfil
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

    // ¡LA SOLUCIÓN MAESTRA! Leemos su Arquetipo REAL desde la base de datos.
    final userAsync = ref.watch(userProvider);
    final themeColor = userAsync.maybeWhen(
      data: (user) => user.archetype == "MAGE" ? Colors.blueAccent : Colors.amber,
      orElse: () => Colors.amber, // Color por defecto mientras carga
    );

    // Lista de mis pantallas base
    final List<Widget> screens = [
      const DashboardScreen(), // Índice 0
      const LootScreen(),      // Índice 1
      const ClanScreen(),      // Índice 2
      const HeroScreen(),      // Índice 3
    ];

    return Scaffold(
      body: screens[currentIndex],
      
      // BARRA INFERIOR ESTILO "GAMING CLIENT"
      bottomNavigationBar: Container(
        height: 65, // Altura precisa y compacta
        decoration: BoxDecoration(
          color: const Color(0xFF0A0A0A), // Fondo casi negro, muy sólido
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
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _TacticalNavItem(
              icon: LucideIcons.layoutGrid, 
              label: "MANDO", 
              index: 0, 
              currentIndex: currentIndex, 
              activeThemeColor: themeColor, 
              onTap: (i) => ref.read(navigationIndexProvider.notifier).state = i,
            ),
            _TacticalNavItem(
              icon: LucideIcons.package, 
              label: "LOOT", 
              index: 1, 
              currentIndex: currentIndex, 
              activeThemeColor: themeColor,
              onTap: (i) => ref.read(navigationIndexProvider.notifier).state = i,
            ),
            _TacticalNavItem(
              icon: LucideIcons.users, 
              label: "CLAN", 
              index: 2, 
              currentIndex: currentIndex, 
              activeThemeColor: themeColor,
              onTap: (i) => ref.read(navigationIndexProvider.notifier).state = i,
            ),
            _TacticalNavItem(
              icon: LucideIcons.user, 
              label: "HÉROE", 
              index: 3, 
              currentIndex: currentIndex, 
              activeThemeColor: themeColor,
              onTap: (i) => ref.read(navigationIndexProvider.notifier).state = i,
            ),
          ],
        ),
      ),
    );
  }
}

// =========================================================================
// WIDGET DEL ÍCONO TÁCTICO (ESTILO RPG)
// =========================================================================
class _TacticalNavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final int index;
  final int currentIndex;
  final Color activeThemeColor; // El color dinámico que viene de la base de datos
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
    // Usamos el color dinámico para el elemento seleccionado, gris para inactivos
    final currentColor = isSelected ? activeThemeColor : Colors.grey.withValues(alpha: 0.4);

    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => onTap(index),
        child: Stack(
          alignment: Alignment.center,
          children: [
            // LÍNEA INDICADORA SUPERIOR (El toque técnico)
            Positioned(
              top: 0,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                curve: Curves.easeOutCubic,
                height: 2.5,
                width: isSelected ? 45 : 0, // La línea se expande al seleccionar
                decoration: BoxDecoration(
                  color: activeThemeColor, // Línea del color de su clase (Azul o Dorado)
                  boxShadow: isSelected 
                    ? [BoxShadow(color: activeThemeColor, blurRadius: 8, spreadRadius: 0.5)] 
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
                  margin: EdgeInsets.only(top: isSelected ? 0 : 4), // Sutil salto hacia arriba
                  child: Icon(
                    icon, 
                    size: isSelected ? 22 : 20,
                    color: currentColor, // Ícono del color de su clase
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  label, 
                  style: TextStyle(
                    color: currentColor, // Texto del color de su clase
                    fontSize: 10, 
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                    letterSpacing: 1.2,
                  )
                ),
              ],
            ),

            // SUTIL RESPLANDOR DE FONDO
            if (isSelected)
              Positioned(
                top: 10,
                child: Container(
                  width: 40,
                  height: 30,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: activeThemeColor.withValues(alpha: 0.08), // Resplandor del color de su clase
                        blurRadius: 15, 
                        spreadRadius: 5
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