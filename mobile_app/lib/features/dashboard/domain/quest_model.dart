// Defino las dificultades
enum QuestDifficulty { easy, medium, hard }

// NUEVO: Defino los tipos de actividad
enum QuestType { habit, quest } 

class Quest {
  final String id;
  final String title;
  final QuestDifficulty difficulty;
  final bool isCompleted;
  
  // NUEVAS VARIABLES
  final QuestType type; 
  final bool isArchived; 

  Quest({
    required this.id,
    required this.title,
    required this.difficulty,
    this.isCompleted = false,
    this.type = QuestType.quest, // Por defecto es una misión única
    this.isArchived = false,
  });
}