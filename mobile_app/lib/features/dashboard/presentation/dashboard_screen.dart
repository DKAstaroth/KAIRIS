import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:mobile_app/config/theme/app_theme.dart';
import 'package:mobile_app/features/dashboard/domain/quest_model.dart';
import 'package:mobile_app/features/dashboard/domain/user_model.dart';
import 'package:mobile_app/features/dashboard/presentation/widgets/quest_item.dart';
import 'package:mobile_app/features/dashboard/data/quest_repository.dart'; 
import 'package:mobile_app/features/dashboard/presentation/widgets/add_quest_modal.dart';
import 'package:mobile_app/features/clan/presentation/clan_screen.dart'; 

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

    // CALCULAMOS EL TEMA GLOBAL PARA EL TABLERO
    final themeColor = userAsync.maybeWhen(
      data: (user) => user.archetype == "MAGE" ? Colors.blueAccent : Colors.amber,
      orElse: () => Colors.amber, 
    );

    return Scaffold(
      backgroundColor: Colors.transparent, // Asegura que se funda con el layout principal
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              
              userAsync.when(
                data: (user) => _LiveHeroStatusCard(user: user, themeColor: themeColor),
                loading: () => Center(child: Padding(padding: const EdgeInsets.all(20.0), child: CircularProgressIndicator(color: themeColor))),
                error: (err, stack) => const Center(child: Text('Error cargando perfil', style: TextStyle(color: Colors.red))),
              ),

              const SizedBox(height: 20),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // TÍTULO Y RELOJ EN TIEMPO REAL CON TEMA DINÁMICO
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("MISIONES ACTIVAS", style: Theme.of(context).textTheme.titleMedium?.copyWith(color: Colors.grey, letterSpacing: 1.1)),
                        const SizedBox(height: 5),
                        StreamBuilder(
                          stream: Stream.periodic(const Duration(minutes: 1)),
                          builder: (context, snapshot) {
                            final now = DateTime.now();
                            final midnight = DateTime(now.year, now.month, now.day + 1);
                            final diff = midnight.difference(now);
                            final hours = diff.inHours;
                            final minutes = diff.inMinutes % 60;
                            
                            return Row(
                              children: [
                                Icon(LucideIcons.clock, color: themeColor, size: 12),
                                const SizedBox(width: 5),
                                Text(
                                  "EL DÍA TERMINA EN: ${hours}H ${minutes}M", 
                                  style: TextStyle(color: themeColor, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1)
                                ),
                              ],
                            );
                          },
                        ),
                      ],
                    ),
                    
                    IconButton(
                      icon: const Icon(LucideIcons.plusCircle, color: Colors.white, size: 24),
                      tooltip: "Forjar Misión",
                      onPressed: () {
                        showModalBottomSheet(
                          context: context, isScrollControlled: true, backgroundColor: Colors.transparent,
                          builder: (context) => const AddQuestModal(),
                        );
                      },
                    )
                  ],
                ),
              ),

              const SizedBox(height: 15),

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
                          if (quest.isCompleted) {
                            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                              content: Text("Esta misión ya fue sellada por hoy."), behavior: SnackBarBehavior.floating,
                            ));
                            return;
                          }

                          final currentUser = ref.read(userProvider).value;
                          final hasClan = currentUser != null && currentUser.clanId != null;
                          
                          final extraText = hasClan 
                              ? "y lanzarás un ataque al Jefe del Gremio." 
                              : "y obtendrás tus recompensas.";

                          final confirm = await showDialog<bool>(
                            context: context,
                            builder: (ctx) => AlertDialog(
                              backgroundColor: const Color(0xFF1E1E1E),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: BorderSide(color: themeColor.withValues(alpha: 0.5))),
                              title: Row(
                                children: [
                                  Icon(LucideIcons.swords, color: themeColor),
                                  const SizedBox(width: 10),
                                  Text("¿SELLAR MISIÓN?", style: TextStyle(color: themeColor, fontSize: 18)),
                                ],
                              ),
                              content: Text(
                                "¿Estás seguro de que deseas completar:\n'${quest.title}'?\n\nAl confirmarlo no podrás deshacerlo $extraText", 
                                style: const TextStyle(color: Colors.white, fontSize: 14)
                              ),
                              actions: [
                                TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text("AÚN NO", style: TextStyle(color: Colors.grey))),
                                ElevatedButton(
                                  style: ElevatedButton.styleFrom(backgroundColor: Colors.greenAccent, foregroundColor: Colors.black),
                                  onPressed: () => Navigator.pop(ctx, true),
                                  child: const Text("¡FORJADA!", style: TextStyle(fontWeight: FontWeight.bold)),
                                )
                              ]
                            )
                          );

                          if (confirm == true) {
                            try {
                              await ref.read(questRepositoryProvider).toggleQuest(quest.id);
                              ref.invalidate(questsProvider);
                              ref.invalidate(userProvider);
                              ref.invalidate(leaderboardProvider);
                              ref.invalidate(clansProvider); 
                            } catch (e) {
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error de conexión: $e")));
                              }
                            }
                          }
                        },
                      ),
                    );
                  },
                ),
                loading: () => Center(child: CircularProgressIndicator(color: themeColor)),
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

class _LiveHeroStatusCard extends StatelessWidget {
  final UserStats user;
  final Color themeColor;
  const _LiveHeroStatusCard({required this.user, required this.themeColor});

  @override
  Widget build(BuildContext context) {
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
        border: Border.all(color: themeColor.withValues(alpha: 0.3), width: 1),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 60, height: 60,
                decoration: BoxDecoration(
                  color: Colors.black, shape: BoxShape.circle,
                  border: Border.all(color: themeColor, width: 2),
                ),
                child: Icon(
                  user.archetype == "WARRIOR" ? LucideIcons.sword : LucideIcons.zap,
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
                          "NIVEL ${user.level} ${user.archetype}",
                          style: TextStyle(color: themeColor, fontWeight: FontWeight.bold, fontSize: 12),
                        ),
                        const Spacer(), 
                        
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.amber.withValues(alpha: 0.1), // El oro siempre es dorado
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
          
          _RPGBar(label: "ENERGÍA VITAL (${user.currentHp}/${user.maxHp})", value: hpPercentage, color: Colors.redAccent),
          const SizedBox(height: 15),
          _RPGBar(label: "EXPERIENCIA (${user.currentXp}/${user.maxXp})", value: xpPercentage, color: themeColor),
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