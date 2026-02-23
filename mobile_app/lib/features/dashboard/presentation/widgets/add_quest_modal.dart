import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:mobile_app/features/dashboard/domain/quest_model.dart';
import 'package:mobile_app/features/dashboard/presentation/dashboard_screen.dart';
import 'package:mobile_app/features/dashboard/data/quest_repository.dart'; // LA IMPORTACIÓN SALVADORA

// Enumeración local para los atributos RPG
enum QuestAttribute { str, int, agi, wil }

class AddQuestModal extends ConsumerStatefulWidget {
  const AddQuestModal({super.key});

  @override
  ConsumerState<AddQuestModal> createState() => _AddQuestModalState();
}

class _AddQuestModalState extends ConsumerState<AddQuestModal> {
  final _formKey = GlobalKey<FormState>();
  String _title = '';
  int _xp = 50;
  QuestDifficulty _difficulty = QuestDifficulty.easy;
  QuestType _type = QuestType.quest;
  QuestAttribute _selectedAttribute = QuestAttribute.int; 

  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      padding: EdgeInsets.fromLTRB(20, 20, 20, bottomPadding + 20),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E1E),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        border: Border(top: BorderSide(color: Colors.white.withValues(alpha: 0.1), width: 1)),
      ),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    "FORJAR NUEVA ACTIVIDAD",
                    style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold, letterSpacing: 1),
                  ),
                  IconButton(
                    icon: const Icon(LucideIcons.x, color: Colors.grey),
                    onPressed: () => Navigator.pop(context),
                  )
                ],
              ),
              const SizedBox(height: 20),
          
              TextFormField(
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  labelText: 'Título de la Misión o Hábito',
                  labelStyle: TextStyle(color: Colors.grey.withValues(alpha: 0.8)),
                  enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: Colors.grey.withValues(alpha: 0.3))),
                  focusedBorder: const OutlineInputBorder(borderSide: BorderSide(color: Colors.white)),
                  prefixIcon: const Icon(LucideIcons.scrollText, color: Colors.grey),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) return 'Por favor ingresa un título';
                  return null;
                },
                onSaved: (value) => _title = value!,
              ),
              const SizedBox(height: 20),
          
              Row(
                children: [
                  Expanded(
                    child: _buildDropdown<QuestType>(
                      value: _type,
                      items: QuestType.values,
                      label: (val) => val == QuestType.habit ? "HÁBITO DIARIO" : "MISIÓN ÚNICA",
                      icon: LucideIcons.repeat,
                      onChanged: (val) => setState(() => _type = val!),
                    ),
                  ),
                  const SizedBox(width: 15),
                  Expanded(
                    child: _buildDropdown<QuestDifficulty>(
                      value: _difficulty,
                      items: QuestDifficulty.values,
                      label: (val) => val.name.toUpperCase(),
                      icon: LucideIcons.swords,
                      onChanged: (val) {
                        setState(() {
                          _difficulty = val!;
                          if (_difficulty == QuestDifficulty.easy) _xp = 50;
                          if (_difficulty == QuestDifficulty.medium) _xp = 100;
                          if (_difficulty == QuestDifficulty.hard) _xp = 200;
                        });
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              const Text("ATRIBUTO A ENTRENAR", style: TextStyle(color: Colors.grey, fontSize: 12)),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildAttributeSelector(QuestAttribute.str, LucideIcons.sword, Colors.orangeAccent, "FUERZA"),
                  _buildAttributeSelector(QuestAttribute.int, LucideIcons.book, Colors.blueAccent, "INTELIGENCIA"),
                  _buildAttributeSelector(QuestAttribute.agi, LucideIcons.zap, Colors.greenAccent, "AGILIDAD"),
                  _buildAttributeSelector(QuestAttribute.wil, LucideIcons.shield, Colors.purpleAccent, "VOLUNTAD"),
                ],
              ),
              const SizedBox(height: 25),
          
              Container(
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(LucideIcons.gift, color: Colors.amber, size: 20),
                    const SizedBox(width: 10),
                    Text(
                      "Recompensa Base: $_xp XP",
                      style: const TextStyle(color: Colors.amber, fontWeight: FontWeight.bold),
                    ),
                    if (_difficulty == QuestDifficulty.hard)
                      const Text(" + COFRE", style: TextStyle(color: Colors.blueAccent, fontWeight: FontWeight.bold))
                  ],
                ),
              ),
              const SizedBox(height: 25),
          
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: Colors.black,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: _isLoading ? null : _submitForm,
                  icon: _isLoading 
                    ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black)) 
                    : const Icon(LucideIcons.hammer),
                  label: const Text("FORJAR ACTIVIDAD", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAttributeSelector(QuestAttribute attr, IconData icon, Color color, String label) {
    final isSelected = _selectedAttribute == attr;
    return GestureDetector(
      onTap: () => setState(() => _selectedAttribute = attr),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
        decoration: BoxDecoration(
          color: isSelected ? color.withValues(alpha: 0.2) : Colors.white.withValues(alpha: 0.05),
          border: Border.all(color: isSelected ? color : Colors.transparent, width: 2),
          borderRadius: BorderRadius.circular(10)
        ),
        child: Column(
          children: [
            Icon(icon, color: isSelected ? color : Colors.grey, size: 24),
            const SizedBox(height: 5),
            Text(label.substring(0, 3), style: TextStyle(color: isSelected ? color : Colors.grey, fontWeight: FontWeight.bold, fontSize: 10))
          ],
        ),
      ),
    );
  }

  Widget _buildDropdown<T>({
    required T value,
    required List<T> items,
    required String Function(T) label,
    required IconData icon,
    required ValueChanged<T?> onChanged,
  }) {
    return DropdownButtonFormField<T>(
      value: value,
      dropdownColor: const Color(0xFF2C2C2C),
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: Colors.grey.withValues(alpha: 0.3))),
        focusedBorder: const OutlineInputBorder(borderSide: BorderSide(color: Colors.white)),
        prefixIcon: Icon(icon, color: Colors.grey, size: 20),
        contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
      ),
      items: items.map((item) => DropdownMenuItem(
        value: item,
        child: Text(label(item)),
      )).toList(),
      onChanged: onChanged,
    );
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) return;
    _formKey.currentState!.save();
    setState(() => _isLoading = true);

    try {
      String attrShort = _selectedAttribute.name.toUpperCase();
      
      await ref.read(questRepositoryProvider).createQuest(
        _title, _difficulty, _xp, _type, attrShort
      );
      
      ref.invalidate(questsProvider);
      if (mounted) Navigator.pop(context);

    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error al forjar: $e"), backgroundColor: Colors.red)
        );
      }
    }
  }
}