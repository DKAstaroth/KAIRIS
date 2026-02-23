import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:mobile_app/features/dashboard/data/quest_repository.dart';
import 'package:mobile_app/features/dashboard/presentation/dashboard_screen.dart'; 

final leaderboardProvider = FutureProvider<List<ClanAlly>>((ref) async {
  return ref.read(questRepositoryProvider).fetchLeaderboard();
});

final clansProvider = FutureProvider<List<ClanInfo>>((ref) async {
  return ref.read(questRepositoryProvider).fetchAllClans();
});

final chatProvider = FutureProvider<List<ChatMessage>>((ref) async {
  return ref.read(questRepositoryProvider).getClanChat();
});

class ClanScreen extends ConsumerWidget {
  const ClanScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userAsync = ref.watch(userProvider);

    return Scaffold(
      backgroundColor: Colors.transparent, 
      body: SafeArea(
        child: userAsync.when(
          data: (user) {
            final themeColor = user.archetype == "MAGE" ? Colors.blueAccent : Colors.amber;
            final btnTextColor = user.archetype == "MAGE" ? Colors.white : Colors.black;

            if (user.clanId == null) {
              return _NoClanView(userGold: user.gold, themeColor: themeColor, btnTextColor: btnTextColor);
            } else {
              return _ClanHQView(
                clanId: user.clanId!, 
                userGold: user.gold, 
                userRole: user.clanRole ?? "VASALLO",
                username: user.username, 
                themeColor: themeColor,
                btnTextColor: btnTextColor,
              );
            }
          },
          loading: () => const Center(child: CircularProgressIndicator(color: Colors.deepPurpleAccent)),
          error: (err, stack) => Center(child: Text("Error: $err", style: const TextStyle(color: Colors.red))),
        ),
      ),
    );
  }
}

class _NoClanView extends ConsumerWidget {
  final int userGold;
  final Color themeColor;
  final Color btnTextColor;
  const _NoClanView({required this.userGold, required this.themeColor, required this.btnTextColor});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final clansAsync = ref.watch(clansProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(25),
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: themeColor.withValues(alpha: 0.2), width: 2)),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [themeColor.withValues(alpha: 0.2), Colors.black],
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("PORTAL DE GREMIOS", style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w900, letterSpacing: 1.5)),
                  const SizedBox(height: 5),
                  Text("Únete a una hermandad o forja tu destino.", style: TextStyle(color: themeColor.withValues(alpha: 0.8), fontSize: 12)),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.amber.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.amber.withValues(alpha: 0.3))
                ),
                child: Row(
                  children: [
                    const Icon(LucideIcons.coins, color: Colors.amber, size: 16),
                    const SizedBox(width: 8),
                    Text("$userGold", style: const TextStyle(color: Colors.amber, fontWeight: FontWeight.w900, fontSize: 16)),
                  ],
                ),
              )
            ],
          ),
        ),

        Padding(
          padding: const EdgeInsets.all(20),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
               boxShadow: [BoxShadow(color: themeColor.withValues(alpha: 0.2), blurRadius: 20, offset: const Offset(0, 5))]
            ),
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: themeColor, 
                foregroundColor: btnTextColor,
                padding: const EdgeInsets.symmetric(vertical: 22),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                elevation: 0,
              ),
              onPressed: () {
                if (userGold < 500) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Requiere 500 de Oro para fundar un Gremio.")));
                  return;
                }
                showDialog(context: context, builder: (ctx) => _CreateClanDialog(themeColor: themeColor, btnTextColor: btnTextColor));
              },
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(LucideIcons.crown, size: 24),
                  const SizedBox(width: 12),
                  const Text("FORJAR NUEVO IMPERIO ", style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, letterSpacing: 1)),
                  Text("(500 Oro)", style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: btnTextColor.withValues(alpha: 0.8))),
                ],
              ),
            ),
          ),
        ),

        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          child: Text("GREMIOS ACTIVOS", style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold, letterSpacing: 1.5, fontSize: 12)),
        ),
        
        Expanded(
          child: clansAsync.when(
            data: (clans) {
              if (clans.isEmpty) return const Center(child: Text("No hay gremios registrados. ¡Sé el primero!", style: TextStyle(color: Colors.grey)));
              return ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: clans.length,
                itemBuilder: (context, index) {
                  final clan = clans[index];
                  return Container(
                    margin: const EdgeInsets.only(bottom: 15),
                    padding: const EdgeInsets.all(2), 
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      gradient: LinearGradient(colors: [themeColor.withValues(alpha: 0.5), Colors.transparent])
                    ),
                    child: Container(
                      padding: const EdgeInsets.all(15),
                      decoration: BoxDecoration(
                        color: const Color(0xFF121212),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(color: themeColor.withValues(alpha: 0.2), shape: BoxShape.circle),
                            child: Icon(LucideIcons.shield, color: themeColor, size: 24),
                          ),
                          const SizedBox(width: 15),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(clan.name.toUpperCase(), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 16, letterSpacing: 1)),
                                const SizedBox(height: 4),
                                Text("${clan.memberCount} Miembros • Nivel ${clan.level}", style: TextStyle(color: Colors.grey.shade400, fontSize: 11)),
                              ],
                            ),
                          ),
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: themeColor.withValues(alpha: 0.2),
                              foregroundColor: themeColor,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10), side: BorderSide(color: themeColor.withValues(alpha: 0.5)))
                            ),
                            onPressed: () async {
                              try {
                                await ref.read(questRepositoryProvider).joinClan(clan.id);
                                ref.invalidate(userProvider);
                                ref.invalidate(clansProvider);
                              } catch (e) {
                                if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString().replaceAll('Exception: ', ''))));
                              }
                            },
                            child: const Text("UNIRSE", style: TextStyle(fontWeight: FontWeight.bold)),
                          )
                        ],
                      ),
                    ),
                  );
                },
              );
            },
            loading: () => Center(child: CircularProgressIndicator(color: themeColor)),
            error: (err, stack) => Center(child: Text("Error: $err", style: const TextStyle(color: Colors.red))),
          ),
        ),
      ],
    );
  }
}

class _ClanHQView extends ConsumerWidget {
  final int clanId;
  final int userGold;
  final String userRole;
  final String username;
  final Color themeColor;
  final Color btnTextColor;
  
  const _ClanHQView({
    required this.clanId, required this.userGold, 
    required this.userRole, required this.username,
    required this.themeColor, required this.btnTextColor
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final clansAsync = ref.watch(clansProvider);
    final leaderboardAsync = ref.watch(leaderboardProvider);
    
    final isMonarch = userRole == "MONARCA";

    return clansAsync.when(
      data: (clans) {
        final myClan = clans.firstWhere((c) => c.id == clanId, orElse: () => ClanInfo(id: 0, name: "Gremio Perdido", description: "", level: 1, goldPool: 0, bossHp: 0, bossMaxHp: 1, memberCount: 1));
        
        // --- LÓGICA DE LA BARRA CORREGIDA ---
        int targetGold = myClan.level * 1000;
        double rawProgress = myClan.goldPool / targetGold;
        double goldProgress = rawProgress > 1.0 ? 1.0 : rawProgress; // Nunca pasará del 100% visualmente
        String progressText = rawProgress >= 1.0 ? "¡ASCENSIÓN DISPONIBLE!" : "${(goldProgress * 100).toStringAsFixed(0)}%";
        
        double bossHpPercent = myClan.bossHp / myClan.bossMaxHp;
        if (bossHpPercent < 0) bossHpPercent = 0;
        double damageDealtPercent = 1.0 - bossHpPercent; 

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(25),
              decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: themeColor.withValues(alpha: 0.2), width: 2)),
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [themeColor.withValues(alpha: 0.2), Colors.black],
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(myClan.name.toUpperCase(), style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w900, letterSpacing: 1.5), overflow: TextOverflow.ellipsis),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(isMonarch ? LucideIcons.crown : LucideIcons.shield, color: themeColor, size: 14),
                            const SizedBox(width: 6),
                            Text("Nivel ${myClan.level} • $userRole", style: TextStyle(color: themeColor, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1)),
                          ],
                        ),
                      ],
                    ),
                  ),
                  PopupMenuButton<String>(
                    icon: Icon(LucideIcons.settings, color: themeColor),
                    color: const Color(0xFF1E1E1E),
                    onSelected: (value) async {
                       if (value == 'LEAVE') {
                          try {
                            await ref.read(questRepositoryProvider).leaveClan();
                            ref.invalidate(userProvider);
                            ref.invalidate(clansProvider);
                          } catch (e) { if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString()))); }
                       } else if (value == 'DISSOLVE') {
                          try { await ref.read(questRepositoryProvider).dissolveClan(); ref.invalidate(userProvider); ref.invalidate(clansProvider); } catch(e) {}
                       }
                    },
                    itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
                      if (isMonarch)
                        const PopupMenuItem<String>(value: 'DISSOLVE', child: Row(children: [Icon(LucideIcons.bomb, color: Colors.red), SizedBox(width: 10), Text('Disolver Imperio', style: TextStyle(color: Colors.red))])),
                      if (!isMonarch)
                        const PopupMenuItem<String>(value: 'LEAVE', child: Row(children: [Icon(LucideIcons.logOut, color: Colors.orange), SizedBox(width: 10), Text('Abandonar Gremio', style: TextStyle(color: Colors.orange))])),
                    ],
                  ),
                ],
              ),
            ),

            Expanded(
              child: DefaultTabController(
                length: 3,
                child: Column(
                  children: [
                    Container(
                      color: Colors.black,
                      child: TabBar(
                        indicatorColor: themeColor,
                        indicatorWeight: 3,
                        labelColor: themeColor,
                        unselectedLabelColor: Colors.grey,
                        dividerColor: Colors.white.withValues(alpha: 0.15), 
                        splashFactory: NoSplash.splashFactory, 
                        overlayColor: MaterialStateProperty.all(Colors.transparent), 
                        labelStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w900, letterSpacing: 1),
                        tabs: const [
                          Tab(icon: Icon(LucideIcons.swords, size: 20), text: "CUARTEL"),
                          Tab(icon: Icon(LucideIcons.messageSquare, size: 20), text: "TABERNA"),
                          Tab(icon: Icon(LucideIcons.users, size: 20), text: "CORTE"),
                        ],
                      ),
                    ),
                    Expanded(
                      child: TabBarView(
                        children: [
                          
                          RefreshIndicator(
                            onRefresh: () async => ref.invalidate(clansProvider),
                            color: themeColor,
                            backgroundColor: const Color(0xFF1E1E1E),
                            child: SingleChildScrollView(
                              physics: const AlwaysScrollableScrollPhysics(),
                              padding: const EdgeInsets.all(20),
                              child: Column(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(20),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF170909), 
                                      borderRadius: BorderRadius.circular(20),
                                      border: Border.all(color: Colors.redAccent.withValues(alpha: 0.5), width: 1.5),
                                      boxShadow: [BoxShadow(color: Colors.redAccent.withValues(alpha: 0.1), blurRadius: 30, spreadRadius: -5)]
                                    ),
                                    child: Column(
                                      children: [
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          children: [
                                            Row(
                                              children: [
                                                const Icon(LucideIcons.skull, color: Colors.redAccent, size: 28),
                                                const SizedBox(width: 12),
                                                Column(
                                                  crossAxisAlignment: CrossAxisAlignment.start,
                                                  children: [
                                                    const Text("DRAGÓN OSCURO", style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 16, letterSpacing: 1)),
                                                    Text("Incursión Activa", style: TextStyle(color: Colors.redAccent.shade100, fontSize: 11, fontWeight: FontWeight.bold)),
                                                  ],
                                                ),
                                              ],
                                            ),
                                            Text("${(bossHpPercent * 100).toStringAsFixed(0)}%", style: const TextStyle(color: Colors.redAccent, fontWeight: FontWeight.w900, fontSize: 20)),
                                          ],
                                        ),
                                        const SizedBox(height: 20),
                                        
                                        Container(
                                          height: 18,
                                          decoration: BoxDecoration(
                                            borderRadius: BorderRadius.circular(10),
                                            boxShadow: [BoxShadow(color: Colors.redAccent.withValues(alpha: 0.3), blurRadius: 10)]
                                          ),
                                          child: ClipRRect(
                                            borderRadius: BorderRadius.circular(10),
                                            child: LinearProgressIndicator(value: bossHpPercent, backgroundColor: Colors.black, color: Colors.redAccent),
                                          ),
                                        ),
                                        const SizedBox(height: 8),
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text("${myClan.bossHp} / ${myClan.bossMaxHp} HP", style: TextStyle(color: Colors.grey.shade500, fontSize: 11, fontWeight: FontWeight.bold)),
                                            const _BossEscapeTimer(),
                                          ],
                                        ),
                                        
                                        const SizedBox(height: 15),
                                        Container(
                                          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
                                          decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.3), borderRadius: BorderRadius.circular(10)),
                                          child: Row(
                                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                            children: [
                                              _MilestoneReward(targetDamage: 0.25, currentDamage: damageDealtPercent, label: "25%", reward: "50 Oro", icon: LucideIcons.coins),
                                              _MilestoneReward(targetDamage: 0.50, currentDamage: damageDealtPercent, label: "50%", reward: "Cofre", icon: LucideIcons.package),
                                              _MilestoneReward(targetDamage: 0.75, currentDamage: damageDealtPercent, label: "75%", reward: "150 Oro", icon: LucideIcons.gem),
                                              _MilestoneReward(targetDamage: 1.00, currentDamage: damageDealtPercent, label: "100%", reward: "Artefacto", icon: LucideIcons.swords, isFinal: true),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),

                                  const SizedBox(height: 25),

                                  Container(
                                    padding: const EdgeInsets.all(20),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF1A1A1A),
                                      borderRadius: BorderRadius.circular(20),
                                      border: Border.all(color: themeColor.withValues(alpha: 0.3)),
                                      boxShadow: [BoxShadow(color: themeColor.withValues(alpha: 0.05), blurRadius: 20)]
                                    ),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          children: [
                                            Row(
                                              children: [
                                                Icon(LucideIcons.landmark, color: themeColor, size: 24),
                                                const SizedBox(width: 10),
                                                const Text("BÓVEDA IMPERIAL", style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, letterSpacing: 1.2, fontSize: 16)),
                                              ],
                                            ),
                                            Container(
                                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                              decoration: BoxDecoration(color: Colors.amber.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
                                              child: Text("${myClan.goldPool} ORO", style: const TextStyle(color: Colors.amber, fontWeight: FontWeight.w900, fontSize: 12)),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 20),
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text("Progreso al Nivel ${myClan.level + 1}", style: TextStyle(color: Colors.grey.shade400, fontSize: 11)),
                                            Text(progressText, style: TextStyle(color: themeColor, fontWeight: FontWeight.bold, fontSize: 12)),
                                          ],
                                        ),
                                        const SizedBox(height: 8),
                                        ClipRRect(
                                          borderRadius: BorderRadius.circular(8),
                                          child: LinearProgressIndicator(value: goldProgress, minHeight: 12, backgroundColor: Colors.black, color: themeColor),
                                        ),
                                        const SizedBox(height: 20),
                                        
                                        Row(
                                          children: [
                                            Expanded(
                                              flex: 3,
                                              child: ElevatedButton.icon(
                                                style: ElevatedButton.styleFrom(
                                                  backgroundColor: themeColor.withValues(alpha: 0.1),
                                                  foregroundColor: themeColor,
                                                  padding: const EdgeInsets.symmetric(vertical: 15),
                                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: themeColor.withValues(alpha: 0.5)))
                                                ),
                                                onPressed: () {
                                                   showDialog(context: context, builder: (ctx) => _DonateDialog(userGold: userGold, themeColor: themeColor, btnTextColor: btnTextColor));
                                                },
                                                icon: const Icon(LucideIcons.coins, size: 18),
                                                label: const Text("APORTAR", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                                              ),
                                            ),
                                            const SizedBox(width: 10),
                                            if (isMonarch)
                                              Expanded(
                                                flex: 4,
                                                child: Container(
                                                  decoration: BoxDecoration(
                                                    borderRadius: BorderRadius.circular(12),
                                                    boxShadow: [BoxShadow(color: themeColor.withValues(alpha: 0.3), blurRadius: 15, offset: const Offset(0, 4))]
                                                  ),
                                                  child: ElevatedButton.icon(
                                                    style: ElevatedButton.styleFrom(
                                                      backgroundColor: themeColor, 
                                                      foregroundColor: btnTextColor, 
                                                      padding: const EdgeInsets.symmetric(vertical: 15),
                                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                                      elevation: 0,
                                                    ),
                                                    onPressed: () {
                                                      showModalBottomSheet(context: context, isScrollControlled: true, backgroundColor: Colors.transparent, builder: (ctx) => _MonarchShopModal(clan: myClan, themeColor: themeColor, btnTextColor: btnTextColor));
                                                    },
                                                    icon: const Icon(LucideIcons.settings, size: 18),
                                                    label: const Text("GESTIONAR", style: TextStyle(fontWeight: FontWeight.w900, fontSize: 12, letterSpacing: 1)),
                                                  ),
                                                ),
                                              ),
                                          ],
                                        ),
                                        
                                        const SizedBox(height: 25),
                                        Divider(color: Colors.white.withValues(alpha: 0.1)),
                                        const SizedBox(height: 15),
                                        
                                        const Text("BENDICIONES ACTIVAS", style: TextStyle(color: Colors.grey, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1.2)),
                                        const SizedBox(height: 15),
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                                          children: [
                                            // --- ¡MAGIA! AQUÍ CONECTAMOS LOS BOOLEANOS AL FRONTEND ---
                                            _ClanBuffModule(icon: LucideIcons.trendingUp, label: "+15% XP GLOBAL", isActive: myClan.buffXpActive),
                                            _ClanBuffModule(icon: LucideIcons.coins, label: "+10% ORO", isActive: myClan.buffGoldActive),
                                          ],
                                        )
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 40),
                                ],
                              ),
                            ),
                          ),

                          Padding(
                            padding: const EdgeInsets.only(top: 10, left: 10, right: 10, bottom: 20),
                            child: _ChatWidget(myUsername: username, themeColor: themeColor),
                          ),

                          RefreshIndicator(
                            onRefresh: () async {
                              ref.invalidate(leaderboardProvider);
                              ref.invalidate(clansProvider);
                            },
                            color: themeColor,
                            backgroundColor: const Color(0xFF1E1E1E),
                            child: leaderboardAsync.when(
                              data: (leaderboard) {
                                return ListView.builder(
                                  physics: const AlwaysScrollableScrollPhysics(),
                                  padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
                                  itemCount: leaderboard.length,
                                  itemBuilder: (context, index) {
                                    final entry = leaderboard[index];
                                    return _LeaderboardCard(entry: entry, myRole: userRole);
                                  },
                                );
                              },
                              loading: () => Center(child: CircularProgressIndicator(color: themeColor)),
                              error: (err, stack) => Center(child: Text("Error: $err", style: const TextStyle(color: Colors.red))),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, s) => Center(child: Text(e.toString(), style: const TextStyle(color: Colors.red))),
    );
  }
}

class _MilestoneReward extends StatelessWidget {
  final double targetDamage;
  final double currentDamage;
  final String label;
  final String reward;
  final IconData icon;
  final bool isFinal;

  const _MilestoneReward({required this.targetDamage, required this.currentDamage, required this.label, required this.reward, required this.icon, this.isFinal = false});

  @override
  Widget build(BuildContext context) {
    bool isUnlocked = currentDamage >= targetDamage;
    Color activeColor = isFinal ? Colors.amber : Colors.greenAccent;

    return Column(
      children: [
        Text(label, style: TextStyle(color: isUnlocked ? activeColor : Colors.grey.shade600, fontSize: 9, fontWeight: FontWeight.w900)),
        const SizedBox(height: 4),
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: isUnlocked ? activeColor.withValues(alpha: 0.2) : Colors.black,
            shape: BoxShape.circle,
            border: Border.all(color: isUnlocked ? activeColor : Colors.grey.withValues(alpha: 0.3), width: 1),
            boxShadow: isUnlocked ? [BoxShadow(color: activeColor.withValues(alpha: 0.4), blurRadius: 5)] : []
          ),
          child: Icon(isUnlocked ? LucideIcons.check : icon, color: isUnlocked ? activeColor : Colors.grey.shade700, size: 14),
        ),
        const SizedBox(height: 4),
        Text(reward, style: TextStyle(color: isUnlocked ? Colors.white : Colors.grey.shade700, fontSize: 8, fontWeight: FontWeight.bold)),
      ],
    );
  }
}

class _ClanBuffModule extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isActive;

  const _ClanBuffModule({required this.icon, required this.label, required this.isActive});

  @override
  Widget build(BuildContext context) {
    final color = isActive ? Colors.purpleAccent : Colors.grey.shade700;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
      decoration: BoxDecoration(
        color: isActive ? Colors.purpleAccent.withValues(alpha: 0.1) : const Color(0xFF141414),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: isActive ? Colors.purpleAccent.withValues(alpha: 0.5) : Colors.white.withValues(alpha: 0.05)),
        boxShadow: isActive ? [BoxShadow(color: Colors.purpleAccent.withValues(alpha: 0.2), blurRadius: 10)] : []
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 18),
          const SizedBox(width: 10),
          Text(label, style: TextStyle(color: isActive ? Colors.white : Colors.grey.shade600, fontSize: 10, fontWeight: FontWeight.bold)),
          const SizedBox(width: 8),
          Container(
            width: 8, height: 8,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              boxShadow: [BoxShadow(color: color.withValues(alpha: 0.5), blurRadius: 5)]
            ),
          )
        ],
      ),
    );
  }
}

class _BossEscapeTimer extends StatelessWidget {
  const _BossEscapeTimer();
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(LucideIcons.clock, color: Colors.grey.shade600, size: 12),
        const SizedBox(width: 4),
        Text("Restablece a medianoche", style: TextStyle(color: Colors.grey.shade600, fontSize: 10)),
      ],
    );
  }
}

class _MonarchShopModal extends ConsumerWidget {
  final ClanInfo clan;
  final Color themeColor;
  final Color btnTextColor;
  const _MonarchShopModal({required this.clan, required this.themeColor, required this.btnTextColor});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.75,
      padding: const EdgeInsets.all(20), 
      decoration: BoxDecoration(
        color: const Color(0xFF0F0F0F),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(25)),
        border: Border(top: BorderSide(color: themeColor.withValues(alpha: 0.5), width: 2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey.withValues(alpha: 0.3), borderRadius: BorderRadius.circular(2))),
          ),
          const SizedBox(height: 20),
          
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    Icon(LucideIcons.crown, color: themeColor, size: 20),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Text("MERCADO REAL", style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w900, letterSpacing: 1.2), overflow: TextOverflow.ellipsis),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(color: Colors.amber.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(LucideIcons.coins, color: Colors.amber, size: 14),
                    const SizedBox(width: 5),
                    Text("${clan.goldPool}", style: const TextStyle(color: Colors.amber, fontWeight: FontWeight.bold, fontSize: 14)),
                  ],
                ),
              )
            ],
          ),
          const SizedBox(height: 10),
          Text("Invierte los fondos del Gremio sabiamente.", style: TextStyle(color: Colors.grey.shade500, fontSize: 11)),
          const SizedBox(height: 20),
          
          Expanded(
            child: ListView(
              children: [
                _ShopItemCard(
                  title: "EXPANDIR IMPERIO",
                  description: "Sube a Nivel ${clan.level + 1}. Aumenta capacidad y vida del Dragón.",
                  cost: clan.level * 1000,
                  currentGold: clan.goldPool,
                  icon: LucideIcons.arrowUpCircle,
                  color: themeColor, 
                  btnTextColor: btnTextColor,
                  onBuy: () async {
                    try {
                      final msg = await ref.read(questRepositoryProvider).buyClanBuff("UPGRADE_CLAN");
                      ref.invalidate(userProvider);
                      ref.invalidate(clansProvider);
                      if (context.mounted) {
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg), backgroundColor: themeColor));
                      }
                    } catch (e) {
                      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString().replaceAll('Exception: ', ''))));
                    }
                  },
                ),
                _ShopItemCard(
                  title: "COFRE HERMANDAD",
                  description: "Otorga 1 Cofre instantáneo a CADA miembro del Gremio.",
                  cost: clan.memberCount * 500, 
                  currentGold: clan.goldPool,
                  icon: LucideIcons.packageOpen,
                  color: themeColor,
                  btnTextColor: btnTextColor,
                  onBuy: () async {
                    try {
                      final msg = await ref.read(questRepositoryProvider).buyClanBuff("BROTHERHOOD_CHESTS");
                      ref.invalidate(userProvider);
                      ref.invalidate(clansProvider);
                      if (context.mounted) {
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg), backgroundColor: themeColor));
                      }
                    } catch (e) {
                      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString().replaceAll('Exception: ', ''))));
                    }
                  },
                ),
                _ShopItemCard(
                  title: "ESTANDARTE DE LUZ",
                  description: "+15% de XP al completar hábitos durante 24 horas para todos.",
                  cost: 2000,
                  currentGold: clan.goldPool,
                  icon: LucideIcons.bookOpen,
                  color: Colors.purpleAccent, 
                  btnTextColor: Colors.white,
                  onBuy: () async {
                    try {
                      final msg = await ref.read(questRepositoryProvider).buyClanBuff("BUFF_XP");
                      ref.invalidate(userProvider);
                      ref.invalidate(clansProvider);
                      if (context.mounted) {
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg), backgroundColor: Colors.purpleAccent));
                      }
                    } catch (e) {
                      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString().replaceAll('Exception: ', ''))));
                    }
                  },
                ),
              ],
            ),
          )
        ],
      ),
    );
  }
}

class _ShopItemCard extends StatelessWidget {
  final String title;
  final String description;
  final int cost;
  final int currentGold;
  final IconData icon;
  final Color color;
  final Color btnTextColor;
  final VoidCallback onBuy;

  const _ShopItemCard({required this.title, required this.description, required this.cost, required this.currentGold, required this.icon, required this.color, required this.btnTextColor, required this.onBuy});

  @override
  Widget build(BuildContext context) {
    bool canAfford = currentGold >= cost;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(15), 
      decoration: BoxDecoration(
        color: const Color(0xFF141414),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: canAfford ? color.withValues(alpha: 0.3) : Colors.white.withValues(alpha: 0.05)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(10)),
                child: Icon(icon, color: color, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 12, letterSpacing: 1)),
                    const SizedBox(height: 4),
                    Text(description, style: TextStyle(color: Colors.grey.shade400, fontSize: 10, height: 1.3)),
                  ],
                ),
              )
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Text("COSTO: ", style: TextStyle(color: Colors.grey, fontSize: 9, fontWeight: FontWeight.bold)),
                  Icon(LucideIcons.coins, color: canAfford ? Colors.amber : Colors.red, size: 12),
                  const SizedBox(width: 4),
                  Text("$cost", style: TextStyle(color: canAfford ? Colors.amber : Colors.red, fontWeight: FontWeight.bold, fontSize: 12)),
                ],
              ),
              SizedBox(
                height: 32, 
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    backgroundColor: canAfford ? color.withValues(alpha: 0.2) : Colors.grey.withValues(alpha: 0.1),
                    foregroundColor: canAfford ? color : Colors.grey,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8), 
                      side: BorderSide(color: canAfford ? color.withValues(alpha: 0.5) : Colors.transparent)
                    ),
                  ),
                  onPressed: canAfford ? onBuy : null,
                  child: Text(canAfford ? "DECRETAR" : "SIN FONDOS", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 9)),
                ),
              )
            ],
          )
        ],
      ),
    );
  }
}

class _ChatWidget extends ConsumerStatefulWidget {
  final String myUsername;
  final Color themeColor;
  const _ChatWidget({required this.myUsername, required this.themeColor});
  @override
  ConsumerState<_ChatWidget> createState() => _ChatWidgetState();
}

class _ChatWidgetState extends ConsumerState<_ChatWidget> {
  final _ctrl = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final chatAsync = ref.watch(chatProvider);
    final color = widget.themeColor;
    
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF0D0D0D), 
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.15)),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.6), blurRadius: 10, offset: const Offset(0, 4))]
      ),
      child: Column(
        children: [
          Expanded(
            child: chatAsync.when(
              data: (msgs) {
                if (msgs.isEmpty) return const Center(child: Text("La taberna está en silencio...", style: TextStyle(color: Colors.grey, fontStyle: FontStyle.italic)));
                final reversed = msgs.reversed.toList();
                return ListView.builder(
                  reverse: true, padding: const EdgeInsets.all(15), itemCount: reversed.length,
                  itemBuilder: (ctx, i) {
                    final msg = reversed[i];
                    final isMe = msg.username == widget.myUsername;
                    IconData roleIcon = LucideIcons.user; Color roleColor = Colors.grey;
                    if (msg.role == "MONARCA") { roleIcon = LucideIcons.crown; roleColor = color; }
                    else if (msg.role == "BARÓN") { roleIcon = LucideIcons.shield; roleColor = Colors.blueAccent; }
                    else if (msg.role == "CABALLERO") { roleIcon = LucideIcons.swords; roleColor = Colors.redAccent; }
                    final timeStr = "${msg.timestamp.hour.toString().padLeft(2, '0')}:${msg.timestamp.minute.toString().padLeft(2, '0')}";

                    return Align(
                      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
                        decoration: BoxDecoration(
                          color: isMe ? color.withValues(alpha: 0.15) : const Color(0xFF1E1E1E),
                          borderRadius: BorderRadius.only(topLeft: const Radius.circular(16), topRight: const Radius.circular(16), bottomLeft: Radius.circular(isMe ? 16 : 4), bottomRight: Radius.circular(isMe ? 4 : 16)),
                          border: Border.all(color: isMe ? color.withValues(alpha: 0.3) : Colors.white.withValues(alpha: 0.05)),
                        ),
                        padding: const EdgeInsets.only(top: 10, left: 14, right: 14, bottom: 6),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(roleIcon, size: 12, color: roleColor), const SizedBox(width: 5),
                                Text(msg.username, style: TextStyle(color: isMe ? color : roleColor, fontSize: 11, fontWeight: FontWeight.bold)),
                              ],
                            ),
                            const SizedBox(height: 5),
                            Text(msg.content, style: const TextStyle(color: Colors.white, fontSize: 13, height: 1.3)),
                            const SizedBox(height: 2),
                            Align(alignment: Alignment.bottomRight, child: Text(timeStr, style: TextStyle(color: Colors.grey.withValues(alpha: 0.5), fontSize: 9, fontWeight: FontWeight.bold)))
                          ]
                        )
                      )
                    );
                  }
                );
              },
              loading: () => Center(child: CircularProgressIndicator(color: color)),
              error: (e,s) => const Center(child: Text("Error de conexión.", style: TextStyle(color: Colors.red))),
            )
          ),
          Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: const Color(0xFF0A0A0A), borderRadius: const BorderRadius.vertical(bottom: Radius.circular(20)),
              boxShadow: [BoxShadow(color: color.withValues(alpha: 0.1), offset: const Offset(0, -3), blurRadius: 10)]
            ),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 2),
                    decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.6), borderRadius: BorderRadius.circular(30), border: Border.all(color: color.withValues(alpha: 0.4), width: 1.2)),
                    child: TextField(
                      controller: _ctrl, style: const TextStyle(color: Colors.white, fontSize: 14), cursorColor: color,
                      decoration: InputDecoration(hintText: "Escribe tu mensaje...", hintStyle: TextStyle(color: Colors.grey.shade600, fontSize: 12, fontStyle: FontStyle.italic), border: InputBorder.none, contentPadding: EdgeInsets.zero),
                      onSubmitted: (_) => _sendMessage(),
                    ),
                  )
                ),
                const SizedBox(width: 12),
                Container(
                  height: 40, width: 40,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle, color: color,
                    boxShadow: [BoxShadow(color: color.withValues(alpha: 0.4), blurRadius: 6, offset: const Offset(0, 2))]
                  ),
                  child: Material(color: Colors.transparent, child: InkWell(borderRadius: BorderRadius.circular(50), onTap: _sendMessage, child: const Icon(LucideIcons.send, color: Colors.white, size: 16))),
                )
              ]
            )
          )
        ]
      )
    );
  }

  void _sendMessage() async {
    final text = _ctrl.text.trim();
    if(text.isEmpty) return;
    _ctrl.clear();
    try { await ref.read(questRepositoryProvider).sendClanChat(text); ref.invalidate(chatProvider); } 
    catch (e) { if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Error al enviar el mensaje"))); }
  }
}

class _DonateDialog extends ConsumerStatefulWidget {
  final int userGold;
  final Color themeColor;
  final Color btnTextColor;
  const _DonateDialog({required this.userGold, required this.themeColor, required this.btnTextColor});
  @override
  ConsumerState<_DonateDialog> createState() => _DonateDialogState();
}

class _DonateDialogState extends ConsumerState<_DonateDialog> {
  final _amountCtrl = TextEditingController();
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: const Color(0xFF1E1E1E),
      title: Text("DONAR A LA BÓVEDA", style: TextStyle(color: widget.themeColor)),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text("El oro donado fortalecerá las arcas. Oro disponible: ${widget.userGold}", style: const TextStyle(color: Colors.grey, fontSize: 12)),
          const SizedBox(height: 15),
          TextField(
            controller: _amountCtrl, style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold), keyboardType: TextInputType.number, textAlign: TextAlign.center,
            decoration: InputDecoration(hintText: "0", hintStyle: TextStyle(color: Colors.grey.withValues(alpha: 0.3)), prefixIcon: Icon(LucideIcons.coins, color: widget.themeColor), enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: widget.themeColor.withValues(alpha: 0.3))), focusedBorder: OutlineInputBorder(borderSide: BorderSide(color: widget.themeColor))),
          ),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text("CANCELAR", style: TextStyle(color: Colors.grey))),
        ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: widget.themeColor, foregroundColor: widget.btnTextColor),
          onPressed: _isLoading ? null : () async {
            int? amount = int.tryParse(_amountCtrl.text);
            if (amount == null || amount <= 0 || amount > widget.userGold) return;
            setState(() => _isLoading = true);
            try {
              final msg = await ref.read(questRepositoryProvider).donateToClan(amount);
              ref.invalidate(userProvider); ref.invalidate(clansProvider);
              if (context.mounted) { Navigator.pop(context); ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg), backgroundColor: widget.themeColor, behavior: SnackBarBehavior.floating)); }
            } catch (e) {
              setState(() => _isLoading = false);
              if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString().replaceAll('Exception: ', '')), backgroundColor: Colors.red));
            }
          },
          child: _isLoading ? const SizedBox(width: 15, height: 15, child: CircularProgressIndicator(color: Colors.black)) : const Text("DONAR"),
        )
      ],
    );
  }
}

class _CreateClanDialog extends ConsumerStatefulWidget {
  final Color themeColor;
  final Color btnTextColor;
  const _CreateClanDialog({required this.themeColor, required this.btnTextColor});
  @override
  ConsumerState<_CreateClanDialog> createState() => _CreateClanDialogState();
}

class _CreateClanDialogState extends ConsumerState<_CreateClanDialog> {
  final _nameCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: const Color(0xFF1E1E1E),
      title: Text("FORJAR GREMIO", style: TextStyle(color: widget.themeColor)),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(controller: _nameCtrl, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: "Nombre del Gremio", labelStyle: TextStyle(color: Colors.grey))),
          const SizedBox(height: 10),
          TextField(controller: _descCtrl, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: "Lema o Descripción", labelStyle: TextStyle(color: Colors.grey))),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text("CANCELAR", style: TextStyle(color: Colors.grey))),
        ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: widget.themeColor, foregroundColor: widget.btnTextColor),
          onPressed: _isLoading ? null : () async {
            if (_nameCtrl.text.isEmpty) return;
            setState(() => _isLoading = true);
            try {
              await ref.read(questRepositoryProvider).createClan(_nameCtrl.text, _descCtrl.text);
              ref.invalidate(userProvider); ref.invalidate(clansProvider); ref.invalidate(leaderboardProvider); 
              if (context.mounted) Navigator.pop(context);
            } catch (e) {
              setState(() => _isLoading = false);
              if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString().replaceAll('Exception: ', '')), backgroundColor: Colors.red));
            }
          },
          child: _isLoading ? const SizedBox(width: 15, height: 15, child: CircularProgressIndicator(color: Colors.black)) : const Text("FUNDAR (-500 Oro)"),
        )
      ],
    );
  }
}

class _LeaderboardCard extends ConsumerWidget { 
  final ClanAlly entry; 
  final String myRole; 
  const _LeaderboardCard({required this.entry, required this.myRole});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    Color rankColor;
    if (entry.rank == 1) { rankColor = const Color(0xFFFFD700); } 
    else if (entry.rank == 2) { rankColor = const Color(0xFFC0C0C0); } 
    else if (entry.rank == 3) { rankColor = const Color(0xFFCD7F32); } 
    else { rankColor = Colors.grey.withValues(alpha: 0.5); }

    bool showAdminMenu = (myRole == "MONARCA" && !entry.isMe);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: entry.isMe ? Colors.white.withValues(alpha: 0.1) : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: entry.isMe ? rankColor.withValues(alpha: 0.8) : Colors.grey.withValues(alpha: 0.2), width: entry.isMe ? 2 : 1),
      ),
      child: Row(
        children: [
          SizedBox(width: 25, child: Text("#${entry.rank}", style: TextStyle(color: rankColor, fontSize: 16, fontWeight: FontWeight.bold))),
          Container(
            padding: const EdgeInsets.all(6), decoration: BoxDecoration(color: Colors.black, shape: BoxShape.circle, border: Border.all(color: rankColor)),
            child: Icon(entry.archetype == "WARRIOR" ? LucideIcons.sword : LucideIcons.zap, color: Colors.white, size: 14),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("[${entry.role}] ${entry.name}", style: TextStyle(color: entry.isMe ? Colors.white : Colors.grey[300], fontSize: 12, fontWeight: FontWeight.bold)),
                Text("NIVEL ${entry.level} ${entry.archetype} • ${entry.currentXp} XP", style: TextStyle(color: rankColor, fontSize: 10)),
              ],
            ),
          ),
          if (showAdminMenu)
            PopupMenuButton<String>(
              icon: const Icon(LucideIcons.moreVertical, color: Colors.grey, size: 18), color: const Color(0xFF1E1E1E),
              onSelected: (value) async {
                try {
                  String msg = "";
                  if (value == "KICK") { msg = await ref.read(questRepositoryProvider).kickMember(entry.id); } 
                  else { msg = await ref.read(questRepositoryProvider).changeMemberRole(entry.id, value); }
                  ref.invalidate(leaderboardProvider); ref.invalidate(userProvider);
                  if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg), backgroundColor: Colors.deepPurple));
                } catch (e) { if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString().replaceAll('Exception: ', '')))); }
              },
              itemBuilder: (context) => [
                const PopupMenuItem(value: "MONARCA", child: Row(children: [Icon(LucideIcons.crown, color: Colors.amber, size: 16), SizedBox(width: 10), Text("Ceder Corona", style: TextStyle(color: Colors.amber, fontSize: 12))])),
                const PopupMenuItem(value: "BARÓN", child: Row(children: [Icon(LucideIcons.shield, color: Colors.white, size: 16), SizedBox(width: 10), Text("Nombrar Barón", style: TextStyle(color: Colors.white, fontSize: 12))])),
                const PopupMenuItem(value: "CABALLERO", child: Row(children: [Icon(LucideIcons.swords, color: Colors.white, size: 16), SizedBox(width: 10), Text("Nombrar Caballero", style: TextStyle(color: Colors.white, fontSize: 12))])),
                const PopupMenuItem(value: "VASALLO", child: Row(children: [Icon(LucideIcons.user, color: Colors.grey, size: 16), SizedBox(width: 10), Text("Degradar a Vasallo", style: TextStyle(color: Colors.grey, fontSize: 12))])),
                const PopupMenuDivider(),
                const PopupMenuItem(value: "KICK", child: Row(children: [Icon(LucideIcons.userX, color: Colors.red, size: 16), SizedBox(width: 10), Text("Expulsar del Gremio", style: TextStyle(color: Colors.red, fontSize: 12))])),
              ],
            ),
        ],
      ),
    );
  }
}