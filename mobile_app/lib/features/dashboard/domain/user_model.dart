class UserStats {
  final String username;
  final int level;
  final int currentXp;
  final int maxXp;
  final String archetype;
  final int chests;
  final int currentHp;
  final int maxHp;
  final int gold;
  final int strength;
  final int intelligence;
  final int agility;
  final int willpower;
  final int? clanId; 
  final String? clanRole; // NUEVO: EL RANGO DEL JUGADOR

  UserStats({
    required this.username, required this.level, required this.currentXp, required this.maxXp, 
    required this.archetype, required this.chests, required this.currentHp, required this.maxHp, 
    required this.gold, required this.strength, required this.intelligence, required this.agility, 
    required this.willpower, this.clanId, this.clanRole,
  });

  factory UserStats.fromJson(Map<String, dynamic> json) {
    return UserStats(
      username: json['username'] ?? 'Héroe',
      level: json['level'] ?? 1,
      currentXp: json['current_xp'] ?? 0,
      maxXp: json['max_xp'] ?? 1000,
      archetype: json['archetype'] ?? 'WARRIOR',
      chests: json['chests'] ?? 0,
      currentHp: json['current_hp'] ?? 100,
      maxHp: json['max_hp'] ?? 100,
      gold: json['gold'] ?? 0,
      strength: json['strength'] ?? 1,
      intelligence: json['intelligence'] ?? 1,
      agility: json['agility'] ?? 1,
      willpower: json['willpower'] ?? 1,
      clanId: json['clan_id'], 
      clanRole: json['clan_role'], // Lee el rol desde el servidor
    );
  }
}