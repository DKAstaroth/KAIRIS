import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:mobile_app/config/theme/app_theme.dart';
import 'package:mobile_app/features/dashboard/domain/quest_model.dart';
import 'package:mobile_app/features/dashboard/domain/user_model.dart';
import 'package:mobile_app/features/dashboard/presentation/widgets/quest_item.dart';
import 'package:mobile_app/features/dashboard/data/quest_repository.dart';
import 'package:mobile_app/features/dashboard/presentation/widgets/add_quest_modal.dart';
import 'package:mobile_app/features/clan/presentation/clan_screen.dart'; // NUEVO: Importo el Clan para sincronizarlo
import 'package:mobile_app/main.dart';

// --- PROVIDERS ---
final questRepositoryProvider = Provider((ref) => QuestRepository());

class QuestsNotifier extends StateNotifier<AsyncValue<List<Quest>>> {
  final QuestRepository repository;
  QuestsNotifier(this.repository) : super(const AsyncValue.loading()) { fetchQuests(); }

  Future<void> fetchQuests() async {
    try {
      final quests = await repository.fetchQuests();
      state = AsyncValue.data(quests);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  Future<void> deleteOptimistic(String id) async {
    if (state is AsyncData) {
      final currentList = state.value!;
      state = AsyncValue.data(currentList.where((q) => q.id != id).toList());
    }
    try {
      await repository.deleteQuest(id);
    } catch (e) {
      fetchQuests();
    }
  }
}

final questsProvider = StateNotifierProvider<QuestsNotifier, AsyncValue<List<Quest>>>((ref) {
  return QuestsNotifier(ref.read(questRepositoryProvider));
});

final userProvider = FutureProvider<UserStats>((ref) async {
  return ref.read(questRepositoryProvider).fetchUserStats();
});

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final questsAsync = ref.watch(questsProvider);
    final userAsync = ref.watch(userProvider); 

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              
              // --- TARJETA DEL HÉROE DINÁMICA ---
              userAsync.when(
                data: (user) => _LiveHeroStatusCard(user: user),
                loading: () => const Center(child: Padding(padding: EdgeInsets.all(20.0), child: CircularProgressIndicator())),
                error: (err, stack) => const Center(child: Text('Error cargando perfil', style: TextStyle(color: Colors.red))),
              ),

              const SizedBox(height: 20),

              // --- TÍTULO DE SECCIÓN Y CONTROLES ---
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "MISIONES ACTIVAS",
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: Colors.grey,
                        letterSpacing: 1.1,
                      ),
                    ),
                    Row(
                      children: [
                        // BOTÓN DE CASTIGO
                        IconButton(
                          icon: const Icon(LucideIcons.flame, color: Colors.redAccent, size: 22),
                          tooltip: "Aplicar Castigo (-15 HP)",
                          onPressed: () {
                            showDialog(
                              context: context,
                              builder: (ctx) => AlertDialog(
                                backgroundColor: const Color(0xFF1E1E1E),
                                title: const Text("¿CONFIRMAR CASTIGO?", style: TextStyle(color: Colors.redAccent)),
                                content: const Text("¿Cediste a un mal hábito? Esto restará 15 puntos de tu Energía Vital.", style: TextStyle(color: Colors.white)),
                                actions: [
                                  TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("CANCELAR", style: TextStyle(color: Colors.grey))),
                                  TextButton(
                                    onPressed: () async {
                                      Navigator.pop(ctx);
                                      try {
                                        await ref.read(questRepositoryProvider).takeDamage();
                                        ref.refresh(userProvider); 
                                        ref.refresh(leaderboardProvider); // NUEVO: Sincronizo el Clan al recibir daño
                                      } catch (e) {
                                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Error al procesar daño")));
                                      }
                                    }, 
                                    child: const Text("SÍ, FALLÉ", style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold))
                                  ),
                                ],
                              )
                            );
                          },
                        ),
                        // Botón Recargar
                        IconButton(
                          icon: const Icon(LucideIcons.refreshCw, color: Colors.grey, size: 20),
                          onPressed: () {
                            ref.refresh(questsProvider);
                            ref.refresh(userProvider);
                            ref.refresh(leaderboardProvider); // NUEVO: Sincronizo el Clan al refrescar manualmente
                          },
                        ),
                        // Botón Forjar Misión
                        IconButton(
                          icon: const Icon(LucideIcons.plusCircle, color: Colors.white, size: 24),
                          onPressed: () {
                            showModalBottomSheet(
                              context: context,
                              isScrollControlled: true,
                              backgroundColor: Colors.transparent,
                              builder: (context) => const AddQuestModal(),
                            );
                          },
                        ),
                      ],
                    )
                  ],
                ),
              ),

              const SizedBox(height: 15),

              // --- LISTA DE MISIONES ---
              questsAsync.when(
                data: (quests) => ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  itemCount: quests.length,
                  itemBuilder: (context, index) {
                    final quest = quests[index];
                    return Dismissible(
                      key: Key(quest.id),
                      direction: DismissDirection.endToStart,
                      background: Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        decoration: BoxDecoration(color: Colors.red.withValues(alpha: 0.8), borderRadius: BorderRadius.circular(12)),
                        alignment: Alignment.centerRight,
                        child: const Icon(LucideIcons.trash2, color: Colors.white),
                      ),
                      onDismissed: (direction) {
                        ref.read(questsProvider.notifier).deleteOptimistic(quest.id);
                      },
                      child: QuestItem(
                        quest: quest,
                        onToggle: () async {
                          try {
                            await ref.read(questRepositoryProvider).toggleQuest(quest.id);
                            ref.refresh(questsProvider);
                            ref.refresh(userProvider);
                            ref.refresh(leaderboardProvider); // NUEVO: ¡El secreto de la sincronización automática!
                          } catch (e) {
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error de conexión: $e")));
                            }
                          }
                        },
                      ),
                    );
                  },
                ),
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (err, stack) => Center(child: Text("Error al cargar: $err", style: const TextStyle(color: Colors.red))),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}

// =========================================================================
// WIDGETS INTERNOS
// =========================================================================

class _LiveHeroStatusCard extends ConsumerWidget {
  final UserStats user;
  const _LiveHeroStatusCard({required this.user});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentArchetype = ref.watch(archetypeProvider);
    final themeFactory = ThemeFactory.getTheme(currentArchetype);

    double xpPercentage = user.currentXp / user.maxXp;
    if (xpPercentage > 1.0) xpPercentage = 1.0;

    double hpPercentage = user.currentHp / user.maxHp;
    if (hpPercentage < 0.0) hpPercentage = 0.0;

    return Container(
      margin: const EdgeInsets.all(20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: themeFactory.energyBarColor.withValues(alpha: 0.3), width: 1),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 60, height: 60,
                decoration: BoxDecoration(
                  color: Colors.black, shape: BoxShape.circle,
                  border: Border.all(color: themeFactory.xpBarColor, width: 2),
                ),
                child: Icon(
                  currentArchetype == Archetype.warrior ? LucideIcons.sword : LucideIcons.zap,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: 15),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      user.username,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold, letterSpacing: 1.2),
                    ),
                    Row(
                      children: [
                        Text(
                          "NIVEL ${user.level} ${currentArchetype.name.toUpperCase()}",
                          style: TextStyle(color: themeFactory.xpBarColor, fontWeight: FontWeight.bold, fontSize: 12),
                        ),
                        const Spacer(), // Empuja el oro hacia la derecha
                        
                        // NUEVO: INDICADOR DE ORO BRILLANTE
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.amber.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.amber.withValues(alpha: 0.3)),
                          ),
                          child: Row(
                            children: [
                              const Icon(LucideIcons.coins, color: Colors.amber, size: 14),
                              const SizedBox(width: 4),
                              Text("${user.gold}", style: const TextStyle(color: Colors.amber, fontWeight: FontWeight.bold, fontSize: 12)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              )
            ],
          ),
          const SizedBox(height: 25),
          
          _RPGBar(label: "ENERGÍA VITAL (${user.currentHp}/${user.maxHp})", value: hpPercentage, color: themeFactory.energyBarColor),
          const SizedBox(height: 15),
          _RPGBar(label: "EXPERIENCIA (${user.currentXp}/${user.maxXp})", value: xpPercentage, color: themeFactory.xpBarColor),
        ],
      ),
    );
  }
}
class _RPGBar extends StatelessWidget {
  final String label; final double value; final Color color;
  const _RPGBar({required this.label, required this.value, required this.color});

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
        SizedBox(
          height: 10,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(5),
            child: Stack(
              children: [
                Container(color: Colors.grey.withValues(alpha: 0.2)),
                FractionallySizedBox(
                  widthFactor: value,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 500),
                    curve: Curves.easeOut,
                    decoration: BoxDecoration(
                      color: color,
                      boxShadow: [BoxShadow(color: color.withValues(alpha: 0.6), blurRadius: 8, offset: const Offset(0, 0))]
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