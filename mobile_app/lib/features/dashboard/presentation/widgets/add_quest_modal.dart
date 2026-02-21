import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:mobile_app/features/dashboard/domain/quest_model.dart';
import 'package:mobile_app/features/dashboard/presentation/dashboard_screen.dart';

class AddQuestModal extends ConsumerStatefulWidget {
  const AddQuestModal({super.key});

  @override
  ConsumerState<AddQuestModal> createState() => _AddQuestModalState();
}

class _AddQuestModalState extends ConsumerState<AddQuestModal> {
  final _titleController = TextEditingController();
  QuestDifficulty _selectedDifficulty = QuestDifficulty.easy;
  QuestType _selectedType = QuestType.quest; // NUEVO: Por defecto es misión única
  int _calculatedXp = 50;

  void _updateXp(QuestDifficulty diff) {
    setState(() {
      _selectedDifficulty = diff;
      if (diff == QuestDifficulty.easy) _calculatedXp = 50;
      if (diff == QuestDifficulty.medium) _calculatedXp = 150;
      if (diff == QuestDifficulty.hard) _calculatedXp = 500;
    });
  }

  void _submit() async {
    if (_titleController.text.trim().isEmpty) return;

    try {
      // 1. Llamo al repositorio enviando los 4 argumentos, incluyendo el tipo!
      await ref.read(questRepositoryProvider).createQuest(
        _titleController.text.trim(),
        _selectedDifficulty,
        _calculatedXp,
        _selectedType, // <--- AQUÍ ESTÁ EL DATO QUE FALTABA
      );

      // 2. Recargo mis misiones en el Dashboard
      ref.invalidate(questsProvider); 

      // 3. Cierro el modal de forma segura
      if (mounted) Navigator.pop(context);
      
    } catch (e) {
      // Verifico que la vista siga existiendo antes de mostrar el mensaje de error (soluciona la línea azul)
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: $e")));
      }
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Para que el teclado no tape el modal
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      padding: EdgeInsets.only(bottom: bottomInset + 20, top: 20, left: 20, right: 20),
      decoration: BoxDecoration(
        color: const Color(0xFF121212),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("FORJAR ACTIVIDAD", style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
          const SizedBox(height: 20),
          
          // --- CAMPO DE TEXTO ---
          TextField(
            controller: _titleController,
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              hintText: "¿Qué misión debes cumplir?",
              hintStyle: TextStyle(color: Colors.grey.withValues(alpha: 0.5)),
              enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: Colors.grey.withValues(alpha: 0.3))),
              focusedBorder: const OutlineInputBorder(borderSide: BorderSide(color: Colors.white)),
            ),
          ),
          const SizedBox(height: 25),

          // --- NUEVO: SELECTOR DE TIPO (HÁBITO VS MISIÓN) ---
          const Text("TIPO DE ACTIVIDAD", style: TextStyle(color: Colors.grey, fontSize: 12)),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _SelectorButton(
                  label: "MISIÓN ÚNICA",
                  icon: LucideIcons.target,
                  isSelected: _selectedType == QuestType.quest,
                  activeColor: Colors.blueAccent,
                  onTap: () => setState(() => _selectedType = QuestType.quest),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _SelectorButton(
                  label: "HÁBITO DIARIO",
                  icon: LucideIcons.repeat,
                  isSelected: _selectedType == QuestType.habit,
                  activeColor: Colors.purpleAccent,
                  onTap: () => setState(() => _selectedType = QuestType.habit),
                ),
              ),
            ],
          ),
          const SizedBox(height: 25),

          // --- SELECTOR DE DIFICULTAD ---
          const Text("NIVEL DE AMENAZA", style: TextStyle(color: Colors.grey, fontSize: 12)),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _DifficultyButton(
                label: "EASY", xp: "50 XP",
                isSelected: _selectedDifficulty == QuestDifficulty.easy,
                color: Colors.green,
                onTap: () => _updateXp(QuestDifficulty.easy),
              ),
              _DifficultyButton(
                label: "MEDIUM", xp: "150 XP",
                isSelected: _selectedDifficulty == QuestDifficulty.medium,
                color: Colors.orange,
                onTap: () => _updateXp(QuestDifficulty.medium),
              ),
              _DifficultyButton(
                label: "HARD", xp: "500 XP",
                isSelected: _selectedDifficulty == QuestDifficulty.hard,
                color: Colors.red,
                onTap: () => _updateXp(QuestDifficulty.hard),
              ),
            ],
          ),
          
          const SizedBox(height: 30),
          
          // --- BOTÓN DE CREAR ---
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: Colors.black,
              ),
              onPressed: _submit,
              child: const Text("AÑADIR AL CÓDICE", style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.5)),
            ),
          )
        ],
      ),
    );
  }
}

// --- WIDGETS INTERNOS REUTILIZABLES ---

// Botón para Dificultad
class _DifficultyButton extends StatelessWidget {
  final String label; final String xp; final bool isSelected; final Color color; final VoidCallback onTap;
  const _DifficultyButton({required this.label, required this.xp, required this.isSelected, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 15),
        decoration: BoxDecoration(
          color: isSelected ? color.withValues(alpha: 0.2) : Colors.transparent,
          border: Border.all(color: isSelected ? color : Colors.grey.withValues(alpha: 0.3)),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          children: [
            Text(label, style: TextStyle(color: isSelected ? color : Colors.grey, fontWeight: FontWeight.bold)),
            Text(xp, style: TextStyle(color: isSelected ? color : Colors.grey, fontSize: 10)),
          ],
        ),
      ),
    );
  }
}

// Botón para Tipo de Actividad (Nuevo)
class _SelectorButton extends StatelessWidget {
  final String label; final IconData icon; final bool isSelected; final Color activeColor; final VoidCallback onTap;
  const _SelectorButton({required this.label, required this.icon, required this.isSelected, required this.activeColor, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? activeColor.withValues(alpha: 0.15) : Colors.transparent,
          border: Border.all(color: isSelected ? activeColor : Colors.grey.withValues(alpha: 0.3)),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: isSelected ? activeColor : Colors.grey, size: 16),
            const SizedBox(width: 8),
            Text(label, style: TextStyle(color: isSelected ? activeColor : Colors.grey, fontSize: 12, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}