enum ChestState {
  stone,    // Huevo de piedra (Mañana) - Valor bajo
  cracked,  // Agrietado/Brillando (Tarde) - Valor medio
  golden    // Dorado/Listo (Noche) - Valor máximo
}

class Chest {
  final String id;
  final ChestState state;
  final DateTime unlockTime; // Hora a la que pasa a Golden

  Chest({
    required this.id,
    required this.state,
    required this.unlockTime,
  });

  // Ayudante para saber si ya se puede abrir con bonus máximo
  bool get isReady => state == ChestState.golden;
}