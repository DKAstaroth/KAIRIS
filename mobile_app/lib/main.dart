import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile_app/config/theme/app_theme.dart';
import 'package:mobile_app/core/presentation/main_layout.dart'; // Importo mi esqueleto principal

// Estado global de mi arquetipo
final archetypeProvider = StateProvider<Archetype>((ref) => Archetype.warrior);

void main() {
  runApp(const ProviderScope(child: KairisApp()));
}

class KairisApp extends ConsumerWidget {
  const KairisApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Observo mi arquetipo actual
    final currentArchetype = ref.watch(archetypeProvider);
    // Obtengo los colores y estilos de mi arquetipo
    final kairisTheme = ThemeFactory.getTheme(currentArchetype);

    // Uso MaterialApp clásico, conectando mi tema y mi pantalla principal
    return MaterialApp(
      title: 'KAIRIS SYSTEM',
      debugShowCheckedModeBanner: false,
      theme: kairisTheme.themeData, // Aplico mi tema dinámico
      
      // Conecto mi barra de navegación inferior como el punto de inicio
      home: const MainLayout(), 
    );
  }
}