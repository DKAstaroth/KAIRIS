import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:mobile_app/features/dashboard/domain/user_model.dart';
import 'package:mobile_app/features/dashboard/presentation/dashboard_screen.dart'; // Usamos el provider del repositorio de aquí

// Provider para consultar la tabla de clasificación
final leaderboardProvider = FutureProvider<List<LeaderboardEntry>>((ref) async {
  return ref.read(questRepositoryProvider).fetchLeaderboard();
});

class ClanScreen extends ConsumerWidget {
  const ClanScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final leaderboardAsync = ref.watch(leaderboardProvider);

    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // --- CABECERA ---
          Padding(
            padding: const EdgeInsets.all(20.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  "TABLA DE CLASIFICACIÓN",
                  style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold, letterSpacing: 1.5),
                ),
                IconButton(
                  icon: const Icon(LucideIcons.refreshCw, color: Colors.grey),
                  onPressed: () => ref.refresh(leaderboardProvider),
                )
              ],
            ),
          ),
          
          // --- LISTA DE ALIADOS/RIVALES ---
          Expanded(
            child: leaderboardAsync.when(
              data: (leaderboard) {
                if (leaderboard.isEmpty) {
                  return const Center(child: Text("NO HAY COMPETIDORES", style: TextStyle(color: Colors.grey)));
                }
                
                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  itemCount: leaderboard.length,
                  itemBuilder: (context, index) {
                    final entry = leaderboard[index];
                    return _LeaderboardCard(entry: entry);
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator(color: Colors.white)),
              error: (err, stack) => Center(child: Text("Error: $err", style: const TextStyle(color: Colors.red))),
            ),
          ),
        ],
      ),
    );
  }
}

// Widget interno para dibujar cada jugador
class _LeaderboardCard extends StatelessWidget {
  final LeaderboardEntry entry;

  const _LeaderboardCard({required this.entry});

  @override
  Widget build(BuildContext context) {
    // Configuro los colores de las medallas
    Color rankColor;
    if (entry.rank == 1) rankColor = const Color(0xFFFFD700); // Oro
    else if (entry.rank == 2) rankColor = const Color(0xFFC0C0C0); // Plata
    else if (entry.rank == 3) rankColor = const Color(0xFFCD7F32); // Bronce
    else rankColor = Colors.grey.withValues(alpha: 0.5); // Otros

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: entry.isMe ? Colors.white.withValues(alpha: 0.1) : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: entry.isMe ? rankColor.withValues(alpha: 0.8) : Colors.grey.withValues(alpha: 0.2),
          width: entry.isMe ? 2 : 1,
        ),
      ),
      child: Row(
        children: [
          // Número de Rango
          SizedBox(
            width: 40,
            child: Text(
              "#${entry.rank}",
              style: TextStyle(color: rankColor, fontSize: 20, fontWeight: FontWeight.bold),
            ),
          ),
          
          // Icono de Clase
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(color: Colors.black, shape: BoxShape.circle, border: Border.all(color: rankColor)),
            child: Icon(
              entry.archetype == "WARRIOR" ? LucideIcons.sword : LucideIcons.zap,
              color: Colors.white, size: 18,
            ),
          ),
          const SizedBox(width: 15),
          
          // Nombre y Nivel
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.name,
                  style: TextStyle(color: entry.isMe ? Colors.white : Colors.grey[300], fontSize: 16, fontWeight: FontWeight.bold),
                ),
                Text(
                  "NIVEL ${entry.level} ${entry.archetype}",
                  style: TextStyle(color: rankColor, fontSize: 12),
                ),
              ],
            ),
          ),
          
          // XP
          Text("${entry.currentXp} XP", style: const TextStyle(color: Colors.grey, fontSize: 12, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}