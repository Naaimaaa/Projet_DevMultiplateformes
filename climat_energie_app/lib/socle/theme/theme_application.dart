import 'package:flutter/material.dart';

class ThemeApplication {
  // Couleurs principales de l'application
  static const Color vert = Color(0xFF176B55);
  static const Color vertClair = Color(0xFFCEE7DE);
  static const Color fond = Color(0xFFF5F7F9);
  static const Color texte = Color(0xFF20352F);
  static const Color texte2 = Color(0xFF66736D);
  static const Color jaune = Color(0xFFF4B942);
  static const Color orange = Color(0xFFE76F51);
  static const Color bordure = Color(0xFFE0E5E3);
  
  static final ThemeData themeClair = ThemeData(
    useMaterial3: true,

    // palette de couleurs
    colorScheme: ColorScheme.fromSeed(
      seedColor: vert,
      primary: vert,
      onPrimary: Colors.white,
      secondary: jaune,
      surface: Colors.white,
      onSurface: texte,
    ),

    scaffoldBackgroundColor: fond,

    // barre du haut
    appBarTheme: const AppBarThemeData(
      backgroundColor: Colors.white,
      foregroundColor: texte,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      centerTitle: true,
      titleTextStyle: TextStyle(
        color: texte,
        fontSize: 20,
        fontWeight: FontWeight.w600,
      ),
    ),

    // cartes
    cardTheme: CardThemeData(
      color: Colors.white,
      surfaceTintColor: Colors.transparent,
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: bordure),
      ),
    ),

    // boutons principaux
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: vert,
        foregroundColor: Colors.white,
        elevation: 0,
        minimumSize: const Size(0, 48),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    ),

    // boutons secondaires
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: vert,
        side: const BorderSide(color: bordure),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    ),

    // champs de saisie
    inputDecorationTheme: InputDecorationThemeData(
      filled: true,
      fillColor: Colors.white,
      hintStyle: const TextStyle(
        color: texte2,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: bordure),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: vert),
      ),
    ),

    // barre de navigation du bas
    navigationBarTheme: const NavigationBarThemeData(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      indicatorColor: vertClair,
      elevation: 0,
    ),

    // menu burger
    drawerTheme: const DrawerThemeData(
      backgroundColor: Colors.white,
    ),

    // notifications 
    snackBarTheme: const SnackBarThemeData(
      backgroundColor: vert,
      contentTextStyle: TextStyle(color: Colors.white),
      behavior: SnackBarBehavior.floating,
    ),

    // curseurs
    sliderTheme: const SliderThemeData(
      activeTrackColor: vert,
      inactiveTrackColor: vertClair,
      thumbColor: vert,
    ),
  );
}
