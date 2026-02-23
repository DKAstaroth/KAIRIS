enum QuestDifficulty { easy, medium, hard }
enum QuestType { quest, habit }

class Quest {
  final String id;
  final String title;
  final QuestDifficulty difficulty;
  final bool isCompleted;
  final QuestType type;
  final bool isArchived;
  
  // NUEVO: Mis variables del motor RPG para leer desde el servidor
  final int streak; 
  final String attributeTarget; 

  Quest({
    required this.id,
    required this.title,
    required this.difficulty,
    this.isCompleted = false,
    this.type = QuestType.quest,
    this.isArchived = false,
    this.streak = 0,
    this.attributeTarget = 'INT',
  });

  // Mi clonador de objetos por si necesito actualizar el estado localmente
  Quest copyWith({
    String? id,
    String? title,
    QuestDifficulty? difficulty,
    bool? isCompleted,
    QuestType? type,
    bool? isArchived,
    int? streak,
    String? attributeTarget,
  }) {
    return Quest(
      id: id ?? this.id,
      title: title ?? this.title,
      difficulty: difficulty ?? this.difficulty,
      isCompleted: isCompleted ?? this.isCompleted,
      type: type ?? this.type,
      isArchived: isArchived ?? this.isArchived,
      streak: streak ?? this.streak,
      attributeTarget: attributeTarget ?? this.attributeTarget,
    );
  }
}