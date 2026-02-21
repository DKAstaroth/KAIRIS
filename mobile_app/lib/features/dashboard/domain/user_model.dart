class UserStats {
  final String username;
  final int level;
  final int currentXp;
  final int maxXp;
  final String archetype;
  final int chests;
  final int currentHp;
  final int maxHp;
  final int gold; // NUEVO: Mi Billetera de Monedas

  UserStats({
    required this.username,
    required this.level,
    required this.currentXp,
    required this.maxXp,
    required this.archetype,
    required this.chests,
    required this.currentHp,
    required this.maxHp,
    required this.gold,
  });

  factory UserStats.fromJson(Map<String, dynamic> json) {
    return UserStats(
      username: json['username'],
      level: json['level'],
      currentXp: json['current_xp'],
      maxXp: json['max_xp'],
      archetype: json['archetype'],
      chests: json['chests'] ?? 0,
      currentHp: json['current_hp'] ?? 100,
      maxHp: json['max_hp'] ?? 100,
      gold: json['gold'] ?? 0, // Leo mis monedas desde Python
    );
  }
}

class LeaderboardEntry {
  final int rank;
  final String name;
  final int level;
  final int currentXp;
  final String archetype;
  final bool isMe;

  LeaderboardEntry({
    required this.rank,
    required this.name,
    required this.level,
    required this.currentXp,
    required this.archetype,
    required this.isMe,
  });

  factory LeaderboardEntry.fromJson(Map<String, dynamic> json) {
    return LeaderboardEntry(
      rank: json['rank'],
      name: json['name'],
      level: json['level'],
      currentXp: json['current_xp'],
      archetype: json['archetype'],
      isMe: json['is_me'],
    );
  }
}