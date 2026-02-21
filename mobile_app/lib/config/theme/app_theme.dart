import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

enum Archetype { warrior, mage }

abstract class KairisTheme {
  ThemeData get themeData;
  Color get energyBarColor;
  Color get xpBarColor;
  TextStyle get headlineStyle;
  String get backgroundAsset;
}

// --- TEMA GUERRERO ---
class WarriorTheme implements KairisTheme {
  @override
  String get backgroundAsset => 'assets/images/warrior_bg.png';
  @override
  Color get energyBarColor => const Color(0xFFD32F2F);
  @override
  Color get xpBarColor => const Color(0xFFFFD700);

  @override
  TextStyle get headlineStyle => GoogleFonts.cinzel(
        fontSize: 28,
        fontWeight: FontWeight.bold,
        color: const Color(0xFFECEFF1),
        letterSpacing: 1.5,
      );

  @override
  ThemeData get themeData => ThemeData.dark().copyWith(
        primaryColor: const Color(0xFFB71C1C),
        scaffoldBackgroundColor: const Color(0xFF120E0E),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFFD32F2F),
          secondary: Color(0xFFFFB300),
          surface: Color(0xFF1E1616),
          onSurface: Color(0xFFE0E0E0),
        ),
        textTheme: GoogleFonts.cinzelTextTheme(ThemeData.dark().textTheme),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFB71C1C),
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
          ),
        ),
      );
}

// --- TEMA MAGO ---
class MageTheme implements KairisTheme {
  @override
  String get backgroundAsset => 'assets/images/mage_bg.png';
  @override
  Color get energyBarColor => const Color(0xFF00E5FF);
  @override
  Color get xpBarColor => const Color(0xFF7C4DFF);

  @override
  TextStyle get headlineStyle => GoogleFonts.shareTechMono(
        fontSize: 24,
        fontWeight: FontWeight.w500,
        color: const Color(0xFFE1F5FE),
        letterSpacing: -0.5,
      );

  @override
  ThemeData get themeData => ThemeData.dark().copyWith(
        primaryColor: const Color(0xFF2979FF),
        scaffoldBackgroundColor: const Color(0xFF050A19),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF2979FF),
          secondary: Color(0xFF00E676),
          surface: Color(0xFF0A1124),
          onSurface: Color(0xFFB3E5FC),
        ),
        textTheme: GoogleFonts.shareTechMonoTextTheme(ThemeData.dark().textTheme),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            // CORRECCIÓN: Usamos .withValues para la transparencia moderna
            backgroundColor: const Color(0xFF2962FF).withValues(alpha: 0.8),
            foregroundColor: const Color(0xFFE1F5FE),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: const BorderSide(color: Color(0xFF40C4FF), width: 1),
            ), 
          ),
        ),
      );
}

class ThemeFactory {
  static KairisTheme getTheme(Archetype archetype) {
    switch (archetype) {
      case Archetype.mage:
        return MageTheme();
      case Archetype.warrior:
        return WarriorTheme();
    }
  }
}