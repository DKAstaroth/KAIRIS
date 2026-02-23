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
      body: SafeArea(
        child: userAsync.when(
          data: (user) {
            if (user.clanId == null) {
              return _NoClanView(userGold: user.gold);
            } else {
              return _ClanHQView(
                clanId: user.clanId!, 
                userGold: user.gold, 
                userRole: user.clanRole ?? "VASALLO",
                username: user.username, 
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

// =========================================================================
// VISTA 1: EL LOBO SOLITARIO
// =========================================================================
class _NoClanView extends ConsumerWidget {
  final int userGold;
  const _NoClanView({required this.userGold});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final clansAsync = ref.watch(clansProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(25),
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: Colors.white.withValues(alpha: 0.05))),
            gradient: RadialGradient(
              center: Alignment.topCenter, radius: 1.5,
              colors: [Colors.deepPurple.withValues(alpha: 0.15), Colors.transparent],
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("PORTAL DE GREMIOS", style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w900, letterSpacing: 1.5)),
                  const SizedBox(height: 5),
                  Text("Únete a una hermandad o forja la tuya.", style: TextStyle(color: Colors.grey.shade400, fontSize: 12)),
                ],
              ),
              Row(
                children: [
                  const Icon(LucideIcons.coins, color: Colors.amber, size: 18),
                  const SizedBox(width: 5),
                  Text("$userGold", style: const TextStyle(color: Colors.amber, fontWeight: FontWeight.bold, fontSize: 16)),
                ],
              )
            ],
          ),
        ),

        Padding(
          padding: const EdgeInsets.all(20),
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.amber.withValues(alpha: 0.1),
              foregroundColor: Colors.amber,
              padding: const EdgeInsets.symmetric(vertical: 20),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(color: Colors.amber.withValues(alpha: 0.5)),
              ),
              elevation: 0,
            ),
            onPressed: () {
              if (userGold < 500) {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("No tienes suficiente oro (500) para fundar un Gremio.")));
                return;
              }
              showDialog(context: context, builder: (ctx) => const _CreateClanDialog());
            },
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(LucideIcons.crown, size: 20),
                SizedBox(width: 10),
                Text("FUNDAR NUEVO GREMIO (500 Oro)", style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, letterSpacing: 1)),
              ],
            ),
          ),
        ),

        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          child: Text("GREMIOS ACTIVOS", style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold, letterSpacing: 1.5)),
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
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(15),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1A1A1A),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(color: Colors.deepPurple.withValues(alpha: 0.2), shape: BoxShape.circle),
                          child: const Icon(LucideIcons.shield, color: Colors.deepPurpleAccent, size: 20),
                        ),
                        const SizedBox(width: 15),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(clan.name.toUpperCase(), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                              Text(clan.description, style: const TextStyle(color: Colors.grey, fontSize: 11), maxLines: 1, overflow: TextOverflow.ellipsis),
                            ],
                          ),
                        ),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(backgroundColor: Colors.deepPurpleAccent, foregroundColor: Colors.white),
                          onPressed: () async {
                            try {
                              await ref.read(questRepositoryProvider).joinClan(clan.id);
                              ref.invalidate(userProvider);
                              ref.invalidate(clansProvider);
                              ref.invalidate(leaderboardProvider);
                              ref.invalidate(chatProvider);
                            } catch (e) {
                              if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString().replaceAll('Exception: ', ''))));
                            }
                          },
                          child: const Text("UNIRSE", style: TextStyle(fontWeight: FontWeight.bold)),
                        )
                      ],
                    ),
                  );
                },
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (err, stack) => Center(child: Text("Error: $err", style: const TextStyle(color: Colors.red))),
          ),
        ),
      ],
    );
  }
}

// =========================================================================
// VISTA 2: EL CUARTEL GENERAL
// =========================================================================
class _ClanHQView extends ConsumerWidget {
  final int clanId;
  final int userGold;
  final String userRole;
  final String username;
  const _ClanHQView({required this.clanId, required this.userGold, required this.userRole, required this.username});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final clansAsync = ref.watch(clansProvider);
    final leaderboardAsync = ref.watch(leaderboardProvider);

    return clansAsync.when(
      data: (clans) {
        final myClan = clans.firstWhere((c) => c.id == clanId, orElse: () => ClanInfo(id: 0, name: "Gremio Perdido", description: "", level: 1, goldPool: 0, bossHp: 0, bossMaxHp: 1, memberCount: 1));
        
        int targetGold = myClan.level * 1000;
        double goldProgress = myClan.goldPool / targetGold;
        double bossProgress = myClan.bossHp / myClan.bossMaxHp;
        if (bossProgress < 0) bossProgress = 0;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // CABECERA FIJA SUPERIOR
            Container(
              padding: const EdgeInsets.all(25),
              decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: Colors.deepPurpleAccent.withValues(alpha: 0.1))),
                gradient: RadialGradient(
                  center: Alignment.topCenter, radius: 1.5,
                  colors: [Colors.deepPurple.withValues(alpha: 0.3), Colors.transparent],
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(myClan.name.toUpperCase(), style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w900, letterSpacing: 2)),
                      const SizedBox(height: 5),
                      Text("Nivel ${myClan.level} • Rol: $userRole", style: const TextStyle(color: Colors.deepPurpleAccent, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1)),
                    ],
                  ),
                  if (userRole == "MONARCA")
                    IconButton(
                      icon: const Icon(LucideIcons.bomb, color: Colors.red), 
                      tooltip: "Disolver Gremio",
                      onPressed: () async {
                        final confirm = await showDialog<bool>(
                          context: context,
                          builder: (ctx) => AlertDialog(
                            backgroundColor: const Color(0xFF1E1E1E),
                            title: const Text("¿DISOLVER EL IMPERIO?", style: TextStyle(color: Colors.red)),
                            content: const Text("Destruirás este Gremio para siempre. Todos serán expulsados y el oro se perderá.", style: TextStyle(color: Colors.white)),
                            actions: [
                              TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text("CANCELAR", style: TextStyle(color: Colors.grey))),
                              ElevatedButton(
                                style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                                onPressed: () => Navigator.pop(ctx, true),
                                child: const Text("DESTRUIR TODO", style: TextStyle(color: Colors.white)),
                              )
                            ],
                          )
                        );

                        if (confirm == true) {
                            try {
                              final msg = await ref.read(questRepositoryProvider).dissolveClan();
                              ref.invalidate(userProvider);
                              ref.invalidate(clansProvider);
                              ref.invalidate(leaderboardProvider);
                              ref.invalidate(chatProvider);
                              if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg), backgroundColor: Colors.redAccent));
                            } catch (e) {
                              if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString().replaceAll('Exception: ', ''))));
                            }
                        }
                      },
                    )
                  else
                    IconButton(
                      icon: const Icon(LucideIcons.logOut, color: Colors.orangeAccent),
                      tooltip: "Abandonar Gremio",
                      onPressed: () async {
                        try {
                          await ref.read(questRepositoryProvider).leaveClan();
                          ref.invalidate(userProvider);
                          ref.invalidate(clansProvider);
                          ref.invalidate(leaderboardProvider);
                          ref.invalidate(chatProvider);
                        } catch (e) {
                            if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString().replaceAll('Exception: ', ''))));
                        }
                      },
                    )
                ],
              ),
            ),

            // NAVEGACIÓN INTERNA (TABS)
            Expanded(
              child: DefaultTabController(
                length: 3,
                child: Column(
                  children: [
                    const TabBar(
                      indicatorColor: Colors.deepPurpleAccent,
                      labelColor: Colors.deepPurpleAccent,
                      unselectedLabelColor: Colors.grey,
                      tabs: [
                        Tab(icon: Icon(LucideIcons.swords, size: 20), text: "CUARTEL"),
                        Tab(icon: Icon(LucideIcons.messageSquare, size: 20), text: "TABERNA"),
                        Tab(icon: Icon(LucideIcons.users, size: 20), text: "CORTE"),
                      ],
                    ),
                    Expanded(
                      child: TabBarView(
                        children: [
                          
                          // PESTAÑA 1: CUARTEL
                          RefreshIndicator(
                            onRefresh: () async => ref.invalidate(clansProvider),
                            color: Colors.deepPurpleAccent,
                            backgroundColor: const Color(0xFF1E1E1E),
                            child: SingleChildScrollView(
                              physics: const AlwaysScrollableScrollPhysics(),
                              child: Column(
                                children: [
                                  // Jefe
                                  Container(
                                    margin: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                                    padding: const EdgeInsets.all(20),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF170909), 
                                      borderRadius: BorderRadius.circular(16),
                                      border: Border.all(color: Colors.redAccent.withValues(alpha: 0.3), width: 1.5),
                                      boxShadow: [BoxShadow(color: Colors.redAccent.withValues(alpha: 0.1), blurRadius: 20, spreadRadius: 1)]
                                    ),
                                    child: Column(
                                      children: [
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          children: [
                                            Row(
                                              children: [
                                                Container(
                                                  padding: const EdgeInsets.all(10),
                                                  decoration: BoxDecoration(color: Colors.red.withValues(alpha: 0.15), shape: BoxShape.circle, border: Border.all(color: Colors.redAccent.withValues(alpha: 0.5))),
                                                  child: const Icon(LucideIcons.skull, color: Colors.redAccent, size: 24),
                                                ),
                                                const SizedBox(width: 15),
                                                Column(
                                                  crossAxisAlignment: CrossAxisAlignment.start,
                                                  children: [
                                                    const Text("DRAGÓN DE SOMBRAS", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14, letterSpacing: 1)),
                                                    const SizedBox(height: 2),
                                                    Text("Jefe de Incursión", style: TextStyle(color: Colors.redAccent.shade100, fontSize: 11, fontWeight: FontWeight.bold)),
                                                  ],
                                                ),
                                              ],
                                            ),
                                            Column(
                                              crossAxisAlignment: CrossAxisAlignment.end,
                                              children: [
                                                Text("${myClan.bossHp}", style: const TextStyle(color: Colors.redAccent, fontWeight: FontWeight.w900, fontSize: 18)),
                                                Text("HP", style: TextStyle(color: Colors.grey.shade500, fontSize: 10, fontWeight: FontWeight.bold)),
                                              ],
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 20),
                                        ClipRRect(
                                          borderRadius: BorderRadius.circular(8),
                                          child: LinearProgressIndicator(value: bossProgress, minHeight: 12, backgroundColor: Colors.black, color: Colors.redAccent),
                                        ),
                                        const SizedBox(height: 12),
                                        const Text("Completa tus hábitos diarios para infligir daño.", style: TextStyle(color: Colors.grey, fontSize: 11, fontStyle: FontStyle.italic)),
                                      ],
                                    ),
                                  ),

                                  // Tesoro
                                  Container(
                                    margin: const EdgeInsets.all(20),
                                    padding: const EdgeInsets.all(20),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF1E1E1E),
                                      borderRadius: BorderRadius.circular(16),
                                      border: Border.all(color: Colors.amber.withValues(alpha: 0.2)),
                                    ),
                                    child: Column(
                                      children: [
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          children: [
                                            const Row(
                                              children: [
                                                Icon(LucideIcons.lock, color: Colors.amber, size: 20),
                                                SizedBox(width: 10),
                                                Text("FONDO COMÚN", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, letterSpacing: 1)),
                                              ],
                                            ),
                                            Text("${myClan.goldPool} / $targetGold Oro", style: const TextStyle(color: Colors.amber, fontWeight: FontWeight.bold, fontSize: 12)),
                                          ],
                                        ),
                                        const SizedBox(height: 12),
                                        ClipRRect(
                                          borderRadius: BorderRadius.circular(5),
                                          child: LinearProgressIndicator(value: goldProgress, minHeight: 8, backgroundColor: Colors.black, color: Colors.amber),
                                        ),
                                        const SizedBox(height: 15),
                                        SizedBox(
                                          width: double.infinity,
                                          child: ElevatedButton.icon(
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor: Colors.amber.withValues(alpha: 0.15),
                                              foregroundColor: Colors.amber,
                                              elevation: 0,
                                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8), side: BorderSide(color: Colors.amber.withValues(alpha: 0.5)))
                                            ),
                                            onPressed: () {
                                               if (userGold <= 0) {
                                                 ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Tus bolsillos están vacíos.")));
                                                 return;
                                               }
                                               showDialog(context: context, builder: (ctx) => _DonateDialog(userGold: userGold));
                                            },
                                            icon: const Icon(LucideIcons.coins, size: 16),
                                            label: Text("DONAR ORO (Tus fondos: $userGold)"),
                                          ),
                                        )
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 20),
                                ],
                              ),
                            ),
                          ),

                          // PESTAÑA 2: LA TABERNA (DISEÑO PREMIUM WHATSAPP)
                          Padding(
                            padding: const EdgeInsets.only(top: 10, left: 10, right: 10, bottom: 20),
                            child: _ChatWidget(myUsername: username),
                          ),

                          // PESTAÑA 3: CORTE
                          RefreshIndicator(
                            onRefresh: () async {
                              ref.invalidate(leaderboardProvider);
                              ref.invalidate(clansProvider);
                            },
                            color: Colors.deepPurpleAccent,
                            backgroundColor: const Color(0xFF1E1E1E),
                            child: leaderboardAsync.when(
                              data: (leaderboard) {
                                return ListView.builder(
                                  physics: const AlwaysScrollableScrollPhysics(),
                                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                                  itemCount: leaderboard.length,
                                  itemBuilder: (context, index) {
                                    final entry = leaderboard[index];
                                    return _LeaderboardCard(entry: entry, myRole: userRole);
                                  },
                                );
                              },
                              loading: () => const Center(child: CircularProgressIndicator()),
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

// =========================================================================
// LA TABERNA REDISEÑADA (ESTILO WHATSAPP MÁGICO + ZONA ARCANA)
// =========================================================================
class _ChatWidget extends ConsumerStatefulWidget {
  final String myUsername;
  const _ChatWidget({required this.myUsername});
  @override
  ConsumerState<_ChatWidget> createState() => _ChatWidgetState();
}

class _ChatWidgetState extends ConsumerState<_ChatWidget> {
  final _ctrl = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final chatAsync = ref.watch(chatProvider);
    
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF0D0D0D), // Fondo muy oscuro
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.deepPurpleAccent.withValues(alpha: 0.15)),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.6), blurRadius: 10, offset: const Offset(0, 4))
        ]
      ),
      child: Column(
        children: [
          // ZONA DE MENSAJES
          Expanded(
            child: chatAsync.when(
              data: (msgs) {
                if (msgs.isEmpty) return const Center(child: Text("La taberna está en silencio...", style: TextStyle(color: Colors.grey, fontStyle: FontStyle.italic)));
                final reversed = msgs.reversed.toList();
                
                return ListView.builder(
                  reverse: true, 
                  padding: const EdgeInsets.all(15),
                  itemCount: reversed.length,
                  itemBuilder: (ctx, i) {
                    final msg = reversed[i];
                    final isMe = msg.username == widget.myUsername;
                    
                    // Lógica visual según Rango
                    IconData roleIcon = LucideIcons.user;
                    Color roleColor = Colors.grey;
                    if (msg.role == "MONARCA") { roleIcon = LucideIcons.crown; roleColor = Colors.amber; }
                    else if (msg.role == "BARÓN") { roleIcon = LucideIcons.shield; roleColor = Colors.blueAccent; }
                    else if (msg.role == "CABALLERO") { roleIcon = LucideIcons.swords; roleColor = Colors.redAccent; }

                    // Formatear Hora (HH:MM)
                    final hora = msg.timestamp.hour.toString().padLeft(2, '0');
                    final min = msg.timestamp.minute.toString().padLeft(2, '0');
                    final timeStr = "$hora:$min";

                    return Align(
                      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
                        decoration: BoxDecoration(
                          // Colores de burbuja tipo WhatsApp
                          color: isMe ? const Color(0xFF2E1A47) : const Color(0xFF1E1E1E),
                          borderRadius: BorderRadius.only(
                            topLeft: const Radius.circular(16),
                            topRight: const Radius.circular(16),
                            bottomLeft: Radius.circular(isMe ? 16 : 4), // La "colita" izquierda
                            bottomRight: Radius.circular(isMe ? 4 : 16), // La "colita" derecha
                          ),
                          border: Border.all(color: isMe ? Colors.deepPurpleAccent.withValues(alpha: 0.3) : Colors.white.withValues(alpha: 0.05)),
                          boxShadow: [
                            BoxShadow(color: Colors.black.withValues(alpha: 0.2), blurRadius: 4, offset: const Offset(0, 2))
                          ]
                        ),
                        padding: const EdgeInsets.only(top: 10, left: 14, right: 14, bottom: 6),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // CABECERA (Nombre + Rango)
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(roleIcon, size: 12, color: roleColor),
                                const SizedBox(width: 5),
                                Text(
                                  msg.username, 
                                  style: TextStyle(color: isMe ? Colors.deepPurpleAccent.shade100 : roleColor, fontSize: 11, fontWeight: FontWeight.bold)
                                ),
                              ],
                            ),
                            const SizedBox(height: 5),
                            
                            // TEXTO DEL MENSAJE
                            Text(msg.content, style: const TextStyle(color: Colors.white, fontSize: 14, height: 1.3)),
                            
                            const SizedBox(height: 2),
                            // HORA (TIMESTAMP)
                            Align(
                              alignment: Alignment.bottomRight,
                              child: Text(timeStr, style: TextStyle(color: Colors.grey.withValues(alpha: 0.5), fontSize: 9, fontWeight: FontWeight.bold)),
                            )
                          ]
                        )
                      )
                    );
                  }
                );
              },
              loading: () => const Center(child: CircularProgressIndicator(color: Colors.deepPurpleAccent)),
              error: (e,s) => const Center(child: Text("Aura de interferencia.", style: TextStyle(color: Colors.red))),
            )
          ),
          
          // =================================================
          // ZONA DE ESCRITURA "ARCANA" MEJORADA
          // =================================================
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
            decoration: BoxDecoration(
              color: const Color(0xFF0A0A0A), // Fondo casi negro
              borderRadius: const BorderRadius.vertical(bottom: Radius.circular(20)),
              // Sutil resplandor mágico hacia arriba para separar del chat
              boxShadow: [
                BoxShadow(
                  color: Colors.deepPurpleAccent.withValues(alpha: 0.1), 
                  offset: const Offset(0, -3), 
                  blurRadius: 10
                )
              ]
            ),
            child: Row(
              children: [
                // CAMPO DE TEXTO "CRISTAL OSCURO"
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.6), // Más oscuro y translúcido
                      borderRadius: BorderRadius.circular(30), // Píldora perfecta
                      border: Border.all(color: Colors.deepPurpleAccent.withValues(alpha: 0.4), width: 1.2),
                    ),
                    child: TextField(
                      controller: _ctrl,
                      style: const TextStyle(color: Colors.white, fontSize: 15),
                      cursorColor: Colors.deepPurpleAccent,
                      decoration: InputDecoration(
                        hintText: "Escribe tu mensaje...",
                        hintStyle: TextStyle(color: Colors.grey.shade600, fontSize: 13.5, fontStyle: FontStyle.italic),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.zero, // Centrar el texto verticalmente
                      ),
                      onSubmitted: (_) => _sendMessage(),
                    ),
                  )
                ),
                const SizedBox(width: 12),
                
                // BOTÓN DE ENVÍO CON DEGRADADO MÁGICO
                Container(
                  height: 42, width: 42,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    // Degradado diagonal para dar volumen
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Colors.deepPurpleAccent, Color(0xFF7B1FA2)] // De morado neón a violeta oscuro
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.deepPurpleAccent.withValues(alpha: 0.4),
                        blurRadius: 6, offset: const Offset(0, 2)
                      )
                    ]
                  ),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(50),
                      onTap: _sendMessage,
                      child: const Icon(LucideIcons.send, color: Colors.white, size: 18),
                    ),
                  ),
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
    try {
      await ref.read(questRepositoryProvider).sendClanChat(text);
      ref.invalidate(chatProvider); 
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Error al enviar el mensaje")));
    }
  }
}

// =========================================================================
// WIDGETS AUXILIARES (DONAR, CREAR, TABLA)
// =========================================================================

class _DonateDialog extends ConsumerStatefulWidget {
  final int userGold;
  const _DonateDialog({required this.userGold});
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
      title: const Text("DONAR A LA BÓVEDA", style: TextStyle(color: Colors.amber)),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text("El oro donado fortalecerá las arcas. Oro disponible: ${widget.userGold}", style: const TextStyle(color: Colors.grey, fontSize: 12)),
          const SizedBox(height: 15),
          TextField(
            controller: _amountCtrl, 
            style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
            keyboardType: TextInputType.number,
            textAlign: TextAlign.center,
            decoration: InputDecoration(
              hintText: "0", hintStyle: TextStyle(color: Colors.grey.withValues(alpha: 0.3)),
              prefixIcon: const Icon(LucideIcons.coins, color: Colors.amber),
              enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: Colors.amber.withValues(alpha: 0.3))),
              focusedBorder: const OutlineInputBorder(borderSide: BorderSide(color: Colors.amber)),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text("CANCELAR", style: TextStyle(color: Colors.grey))),
        ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: Colors.amber, foregroundColor: Colors.black),
          onPressed: _isLoading ? null : () async {
            int? amount = int.tryParse(_amountCtrl.text);
            if (amount == null || amount <= 0 || amount > widget.userGold) return;
            
            setState(() => _isLoading = true);
            try {
              final msg = await ref.read(questRepositoryProvider).donateToClan(amount);
              ref.invalidate(userProvider);
              ref.invalidate(clansProvider);
              if (context.mounted) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg), backgroundColor: Colors.amber, behavior: SnackBarBehavior.floating));
              }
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
  const _CreateClanDialog();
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
      title: const Text("FORJAR GREMIO", style: TextStyle(color: Colors.amber)),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _nameCtrl, style: const TextStyle(color: Colors.white),
            decoration: const InputDecoration(labelText: "Nombre del Gremio", labelStyle: TextStyle(color: Colors.grey)),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _descCtrl, style: const TextStyle(color: Colors.white),
            decoration: const InputDecoration(labelText: "Lema o Descripción", labelStyle: TextStyle(color: Colors.grey)),
          ),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text("CANCELAR", style: TextStyle(color: Colors.grey))),
        ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: Colors.amber, foregroundColor: Colors.black),
          onPressed: _isLoading ? null : () async {
            if (_nameCtrl.text.isEmpty) return;
            setState(() => _isLoading = true);
            try {
              await ref.read(questRepositoryProvider).createClan(_nameCtrl.text, _descCtrl.text);
              ref.invalidate(userProvider);
              ref.invalidate(clansProvider);
              ref.invalidate(leaderboardProvider); 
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
    if (entry.rank == 1) rankColor = const Color(0xFFFFD700); 
    else if (entry.rank == 2) rankColor = const Color(0xFFC0C0C0); 
    else if (entry.rank == 3) rankColor = const Color(0xFFCD7F32); 
    else rankColor = Colors.grey.withValues(alpha: 0.5); 

    bool showAdminMenu = (myRole == "MONARCA" && !entry.isMe);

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
          SizedBox(width: 30, child: Text("#${entry.rank}", style: TextStyle(color: rankColor, fontSize: 18, fontWeight: FontWeight.bold))),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(color: Colors.black, shape: BoxShape.circle, border: Border.all(color: rankColor)),
            child: Icon(entry.archetype == "WARRIOR" ? LucideIcons.sword : LucideIcons.zap, color: Colors.white, size: 16),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "[${entry.role}] ${entry.name}", 
                  style: TextStyle(color: entry.isMe ? Colors.white : Colors.grey[300], fontSize: 14, fontWeight: FontWeight.bold)
                ),
                Text("NIVEL ${entry.level} ${entry.archetype} • ${entry.currentXp} XP", style: TextStyle(color: rankColor, fontSize: 11)),
              ],
            ),
          ),
          
          if (showAdminMenu)
            PopupMenuButton<String>(
              icon: const Icon(LucideIcons.moreVertical, color: Colors.grey),
              color: const Color(0xFF1E1E1E),
              onSelected: (value) async {
                try {
                  String msg = "";
                  if (value == "KICK") {
                    msg = await ref.read(questRepositoryProvider).kickMember(entry.id);
                  } else {
                    msg = await ref.read(questRepositoryProvider).changeMemberRole(entry.id, value);
                  }
                  ref.invalidate(leaderboardProvider);
                  ref.invalidate(userProvider);
                  if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg), backgroundColor: Colors.deepPurple));
                } catch (e) {
                  if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString().replaceAll('Exception: ', ''))));
                }
              },
              itemBuilder: (context) => [
                const PopupMenuItem(value: "MONARCA", child: Row(children: [Icon(LucideIcons.crown, color: Colors.amber, size: 18), SizedBox(width: 10), Text("Ceder Corona", style: TextStyle(color: Colors.amber))])),
                const PopupMenuItem(value: "BARÓN", child: Row(children: [Icon(LucideIcons.shield, color: Colors.white, size: 18), SizedBox(width: 10), Text("Nombrar Barón", style: TextStyle(color: Colors.white))])),
                const PopupMenuItem(value: "CABALLERO", child: Row(children: [Icon(LucideIcons.swords, color: Colors.white, size: 18), SizedBox(width: 10), Text("Nombrar Caballero", style: TextStyle(color: Colors.white))])),
                const PopupMenuItem(value: "VASALLO", child: Row(children: [Icon(LucideIcons.user, color: Colors.grey, size: 18), SizedBox(width: 10), Text("Degradar a Vasallo", style: TextStyle(color: Colors.grey))])),
                const PopupMenuDivider(),
                const PopupMenuItem(value: "KICK", child: Row(children: [Icon(LucideIcons.userX, color: Colors.red, size: 18), SizedBox(width: 10), Text("Expulsar del Gremio", style: TextStyle(color: Colors.red))])),
              ],
            ),
        ],
      ),
    );
  }
}