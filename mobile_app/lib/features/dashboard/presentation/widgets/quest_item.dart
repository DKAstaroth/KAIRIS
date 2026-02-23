import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:mobile_app/config/theme/app_theme.dart';
import 'package:mobile_app/features/dashboard/domain/quest_model.dart';
import 'package:mobile_app/main.dart'; // Para leer el arquetipo

class QuestItem extends ConsumerWidget {
  final Quest quest;
  final VoidCallback onToggle; // Qué pasa cuando le damos click

  const QuestItem({
    super.key,
    required this.quest,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Obtenemos el tema actual (Guerrero/Mago)
    final currentArchetype = ref.watch(archetypeProvider);
    final themeFactory = ThemeFactory.getTheme(currentArchetype);
    
    // Color base según el tema
    final accentColor = themeFactory.xpBarColor; 

    // LÓGICA FASE 2: Asigno un color al atributo RPG
    Color attrColor = Colors.grey;
    String attrText = quest.attributeTarget.toUpperCase();
    if (attrText == "STR") attrColor = Colors.orangeAccent;
    if (attrText == "INT") attrColor = Colors.blueAccent;
    if (attrText == "AGI") attrColor = Colors.greenAccent;
    if (attrText == "WIL") attrColor = Colors.purpleAccent;

    return GestureDetector(
      onTap: onToggle,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300), // Animación suave
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          // Si está completa, se oscurece. Si no, tiene el color de las tarjetas.
          color: quest.isCompleted 
              ? Colors.black.withValues(alpha: 0.3) 
              : Theme.of(context).cardColor.withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            // Borde brillante si está activa, gris si está completa
            color: quest.isCompleted 
                ? Colors.grey.withValues(alpha: 0.2) 
                : accentColor.withValues(alpha: 0.3),
            width: 1,
          ),
        ),
        child: Row(
          children: [
            // 1. EL CHECKBOX RPG
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: quest.isCompleted ? Colors.grey : accentColor,
                  width: 2,
                ),
                color: quest.isCompleted ? accentColor.withValues(alpha: 0.2) : null,
              ),
              child: quest.isCompleted
                  ? Icon(LucideIcons.check, size: 16, color: accentColor)
                  : null,
            ),
            
            const SizedBox(width: 16),
            
            // 2. TEXTO DE LA MISIÓN Y ESTADÍSTICAS RPG
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    quest.title,
                    style: TextStyle(
                      fontSize: 16,
                      // Si está completa, tachamos el texto
                      decoration: quest.isCompleted ? TextDecoration.lineThrough : null,
                      color: quest.isCompleted ? Colors.grey : Colors.white,
                    ),
                  ),
                  const SizedBox(height: 6), // Separación
                  
                  // FILA DE DETALLES: Dificultad, Atributo y Racha
                  Row(
                    children: [
                      Text(
                        _getDifficultyLabel(quest.difficulty),
                        style: TextStyle(
                          fontSize: 10,
                          color: _getDifficultyColor(quest.difficulty),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(width: 10),
                      
                      // EL ATRIBUTO ENTRENADO (Ej: INT, STR)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: attrColor.withValues(alpha: 0.1), 
                          borderRadius: BorderRadius.circular(4), 
                          border: Border.all(color: attrColor.withValues(alpha: 0.3))
                        ),
                        child: Text(attrText, style: TextStyle(color: attrColor, fontSize: 9, fontWeight: FontWeight.bold)),
                      ),
                      
                      // LA RACHA DE FUEGO (Solo aparece en hábitos si es > 0)
                      if (quest.type == QuestType.habit && quest.streak > 0) ...[
                        const SizedBox(width: 10),
                        Row(
                          children: [
                            const Icon(LucideIcons.flame, color: Colors.deepOrangeAccent, size: 12),
                            const SizedBox(width: 2),
                            Text("${quest.streak}", style: const TextStyle(color: Colors.deepOrangeAccent, fontSize: 10, fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            
            // 3. RECOMPENSA (XP)
            if (!quest.isCompleted)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.black,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  "+${_getXPValue(quest.difficulty)} XP",
                  style: TextStyle(color: themeFactory.xpBarColor, fontSize: 10, fontWeight: FontWeight.bold),
                ),
              )
          ],
        ),
      ),
    );
  }

  // Ayudantes para mostrar datos bonitos
  String _getDifficultyLabel(QuestDifficulty d) {
    switch (d) {
      case QuestDifficulty.easy: return "RANGO F (FÁCIL)";
      case QuestDifficulty.medium: return "RANGO C (MEDIA)";
      case QuestDifficulty.hard: return "RANGO S (DIFÍCIL)";
    }
  }

  Color _getDifficultyColor(QuestDifficulty d) {
    switch (d) {
      case QuestDifficulty.easy: return Colors.greenAccent;
      case QuestDifficulty.medium: return Colors.orangeAccent;
      case QuestDifficulty.hard: return Colors.redAccent;
    }
  }

  int _getXPValue(QuestDifficulty d) {
    switch (d) {
      case QuestDifficulty.easy: return 50;
      case QuestDifficulty.medium: return 150;
      case QuestDifficulty.hard: return 500;
    }
  }
}