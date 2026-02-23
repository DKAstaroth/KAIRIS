import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:mobile_app/features/dashboard/domain/quest_model.dart';
import 'package:mobile_app/features/dashboard/presentation/dashboard_screen.dart';
import 'package:mobile_app/features/dashboard/data/quest_repository.dart'; 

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
    
    final user = ref.watch(userProvider).value;
    final themeColor = (user?.archetype == "MAGE") ? Colors.blueAccent : Colors.amber;
    final isHard = _difficulty == QuestDifficulty.hard;
    final rewardColor = isHard ? Colors.redAccent : themeColor;

    return Container(
      padding: EdgeInsets.fromLTRB(25, 25, 25, bottomPadding + 25),
      decoration: BoxDecoration(
        color: const Color(0xFF0F0F0F), 
        borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
        border: Border(top: BorderSide(color: themeColor.withValues(alpha: 0.3), width: 2)),
        boxShadow: [
          BoxShadow(color: themeColor.withValues(alpha: 0.1), blurRadius: 40, spreadRadius: 5)
        ]
      ),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // --- CABECERA ---
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Icon(LucideIcons.hammer, color: themeColor, size: 24),
                      const SizedBox(width: 10),
                      Text(
                        "FORJAR ACTIVIDAD",
                        style: TextStyle(color: themeColor, fontSize: 18, fontWeight: FontWeight.w900, letterSpacing: 1.5),
                      ),
                    ],
                  ),
                  IconButton(
                    icon: const Icon(LucideIcons.x, color: Colors.grey),
                    onPressed: () => Navigator.pop(context),
                  )
                ],
              ),
              const SizedBox(height: 25),
          
              // --- CAMPO DE TEXTO ---
              TextFormField(
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                cursorColor: themeColor,
                decoration: InputDecoration(
                  labelText: 'Título del Desafío',
                  labelStyle: TextStyle(color: Colors.grey.withValues(alpha: 0.8), fontWeight: FontWeight.normal),
                  filled: true,
                  fillColor: const Color(0xFF1A1A1A),
                  enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide(color: Colors.grey.withValues(alpha: 0.1))),
                  focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide(color: themeColor)),
                  prefixIcon: Icon(LucideIcons.scrollText, color: themeColor),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) return 'Todo desafío necesita un nombre.';
                  return null;
                },
                onSaved: (value) => _title = value!,
              ),
              const SizedBox(height: 20),
          
              // --- SELECTORES DE TIPO Y DIFICULTAD ---
              Row(
                children: [
                  Expanded(
                    child: _buildDropdown<QuestType>(
                      value: _type,
                      items: QuestType.values,
                      label: (val) => val == QuestType.habit ? "HÁBITO DIARIO" : "DESAFÍO",
                      icon: LucideIcons.repeat,
                      color: themeColor,
                      onChanged: (val) => setState(() => _type = val!),
                    ),
                  ),
                  const SizedBox(width: 15),
                  Expanded(
                    child: _buildDropdown<QuestDifficulty>(
                      value: _difficulty,
                      items: QuestDifficulty.values,
                      label: (val) {
                        if (val == QuestDifficulty.easy) return "BÁSICO";
                        if (val == QuestDifficulty.medium) return "MODERADO";
                        return "AVANZADO";
                      },
                      icon: LucideIcons.swords,
                      color: rewardColor,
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
              const SizedBox(height: 25),

              // --- SELECTOR DE ATRIBUTOS ---
              Text("ATRIBUTO A FORTALECER", style: TextStyle(color: Colors.grey.shade600, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 2)),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildAttributeSelector(QuestAttribute.str, LucideIcons.sword, Colors.orangeAccent, "FUE"),
                  _buildAttributeSelector(QuestAttribute.int, LucideIcons.book, Colors.blueAccent, "INT"),
                  _buildAttributeSelector(QuestAttribute.agi, LucideIcons.zap, Colors.greenAccent, "AGI"),
                  _buildAttributeSelector(QuestAttribute.wil, LucideIcons.shield, Colors.purpleAccent, "VOL"),
                ],
              ),
              const SizedBox(height: 30),
          
              // --- CAJA DE RECOMPENSA (CORREGIDA CON WRAP) ---
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 10),
                decoration: BoxDecoration(
                  color: rewardColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: rewardColor.withValues(alpha: 0.3)),
                ),
                // Usamos WRAP en lugar de ROW para evitar el overflow
                child: Wrap(
                  alignment: WrapAlignment.center,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8, // Espacio horizontal entre elementos
                  runSpacing: 5, // Espacio vertical si salta de línea
                  children: [
                    // Parte 1: XP
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(LucideIcons.star, color: rewardColor, size: 20),
                        const SizedBox(width: 6),
                        Text(
                          "Recompensa Base: $_xp XP",
                          style: TextStyle(color: rewardColor, fontWeight: FontWeight.w900, fontSize: 15),
                        ),
                      ],
                    ),
                    // Parte 2: Cofre (si aplica)
                    if (isHard) ...[
                       Row(
                         mainAxisSize: MainAxisSize.min,
                         children: [
                           Text("+", style: TextStyle(color: rewardColor.withValues(alpha: 0.6), fontWeight: FontWeight.bold)),
                           const SizedBox(width: 6),
                           const Icon(LucideIcons.package, color: Colors.blueAccent, size: 18),
                           const SizedBox(width: 4),
                           const Text("COFRE", style: TextStyle(color: Colors.blueAccent, fontWeight: FontWeight.w900, fontSize: 15))
                         ]
                       )
                    ]
                  ],
                ),
              ),
              const SizedBox(height: 25),
          
              // --- BOTÓN PRINCIPAL ---
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: themeColor,
                    foregroundColor: Colors.black,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                    elevation: 0,
                  ),
                  onPressed: _isLoading ? null : _submitForm,
                  icon: _isLoading 
                    ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black)) 
                    : const Icon(LucideIcons.checkCheck),
                  label: Text(
                    _isLoading ? "FORJANDO..." : "SELLAR CONTRATO", 
                    style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16, letterSpacing: 1.5)
                  ),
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
        width: 65, height: 75,
        decoration: BoxDecoration(
          color: isSelected ? color.withValues(alpha: 0.2) : const Color(0xFF1A1A1A),
          border: Border.all(color: isSelected ? color : Colors.transparent, width: 2),
          borderRadius: BorderRadius.circular(15),
          boxShadow: isSelected ? [BoxShadow(color: color.withValues(alpha: 0.3), blurRadius: 10)] : []
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: isSelected ? color : Colors.grey, size: 28),
            const SizedBox(height: 6),
            Text(label, style: TextStyle(color: isSelected ? color : Colors.grey, fontWeight: FontWeight.w900, fontSize: 11))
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
    required Color color,
    required ValueChanged<T?> onChanged,
  }) {
    return DropdownButtonFormField<T>(
      initialValue: value, 
      dropdownColor: const Color(0xFF2C2C2C),
      icon: const Icon(LucideIcons.chevronDown, color: Colors.grey, size: 16),
      isExpanded: true,
      style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
      decoration: InputDecoration(
        filled: true,
        fillColor: const Color(0xFF1A1A1A),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide(color: Colors.grey.withValues(alpha: 0.1))),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide(color: color)),
        prefixIcon: Icon(icon, color: color, size: 16), 
        contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 15),
      ),
      items: items.map((item) => DropdownMenuItem(
        value: item,
        child: Text(label(item), overflow: TextOverflow.ellipsis),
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