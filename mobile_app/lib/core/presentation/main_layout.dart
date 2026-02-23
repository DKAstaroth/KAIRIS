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

    // Lista de mis pantallas base
    final List<Widget> screens = [
      const DashboardScreen(), // Índice 0
      const LootScreen(),      // Índice 1
      const ClanScreen(),      // Índice 2
      const HeroScreen(),      // Índice 3
    ];

    return Scaffold(
      body: screens[currentIndex],
      
      // Mi barra de navegación inferior
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: Colors.grey.withValues(alpha: 0.2), width: 1)),
        ),
        child: BottomNavigationBar(
          currentIndex: currentIndex,
          onTap: (index) => ref.read(navigationIndexProvider.notifier).state = index,
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
          selectedItemColor: Colors.white,
          unselectedItemColor: Colors.grey.withValues(alpha: 0.5),
          type: BottomNavigationBarType.fixed,
          items: const [
            BottomNavigationBarItem(icon: Icon(LucideIcons.layoutGrid), label: "MANDO"),
            BottomNavigationBarItem(icon: Icon(LucideIcons.package), label: "LOOT"),
            BottomNavigationBarItem(icon: Icon(LucideIcons.users), label: "CLAN"),
            BottomNavigationBarItem(icon: Icon(LucideIcons.user), label: "HÉROE"),
          ],
        ),
      ),
    );
  }
}