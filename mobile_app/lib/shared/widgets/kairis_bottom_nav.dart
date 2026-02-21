import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons/lucide_icons.dart';

// Esta clase es el "Shell" (Caparazón) que envuelve a las pantallas.
// Recibe el "child" (la pantalla actual) y le pone la barra abajo.
class KairisScaffoldWithNavBar extends StatelessWidget {
  final StatefulNavigationShell navigationShell;

  const KairisScaffoldWithNavBar({
    super.key,
    required this.navigationShell,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context); // Obtengo el tema actual (Mago o Guerrero)

    return Scaffold(
      body: navigationShell, // Aquí se muestra el Dashboard, Incubadora, etc.
      bottomNavigationBar: NavigationBar(
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: (index) {
          // Navegar a la rama correspondiente (con estado persistente)
          navigationShell.goBranch(
            index,
            initialLocation: index == navigationShell.currentIndex,
          );
        },
        // Estilizo la barra según el arquetipo activo
        backgroundColor: theme.scaffoldBackgroundColor,
        indicatorColor: theme.primaryColor.withValues(alpha: 0.3),
        destinations: const [
          NavigationDestination(
            icon: Icon(LucideIcons.layoutDashboard),
            label: 'Mando',
          ),
          NavigationDestination(
            icon: Icon(LucideIcons.box), // Icono de cofre/incubadora
            label: 'Loot',
          ),
          NavigationDestination(
            icon: Icon(LucideIcons.users),
            label: 'Clan',
          ),
          NavigationDestination(
            icon: Icon(LucideIcons.user),
            label: 'Héroe',
          ),
        ],
      ),
    );
  }
}