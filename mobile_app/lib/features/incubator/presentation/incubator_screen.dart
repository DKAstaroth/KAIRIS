import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile_app/features/incubator/domain/chest_model.dart';
import 'package:mobile_app/features/incubator/presentation/widgets/incubator_chest_widget.dart';

// ESTADO DE PRUEBA: Un cofre que está en estado "Cracked" (Medio camino)
final chestProvider = StateProvider<Chest>((ref) => Chest(
  id: 'daily_chest',
  state: ChestState.cracked, 
  unlockTime: DateTime.now().add(const Duration(hours: 4)),
));

class IncubatorScreen extends ConsumerWidget {
  const IncubatorScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final chest = ref.watch(chestProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text("INCUBADORA DE LOOT"),
        backgroundColor: Colors.transparent,
        centerTitle: true,
      ),
      body: Center(
        child: IncubatorChestWidget(
          chest: chest,
          onTap: () {
            // Lógica simple de prueba:
            // Si tocas el cofre, cambia de estado cíclicamente para que veas las animaciones
            ChestState nextState;
            if (chest.state == ChestState.stone) nextState = ChestState.cracked;
            else if (chest.state == ChestState.cracked) nextState = ChestState.golden;
            else nextState = ChestState.stone;

            // Actualizamos el estado
            ref.read(chestProvider.notifier).state = Chest(
              id: chest.id,
              state: nextState,
              unlockTime: DateTime.now(),
            );
            
            // Feedback visual simple (Toast/Snackbar)
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text("ESTADO DEL COFRE: ${nextState.name.toUpperCase()}"),
                duration: const Duration(milliseconds: 500),
                backgroundColor: Colors.black,
              ),
            );
          },
        ),
      ),
    );
  }
}