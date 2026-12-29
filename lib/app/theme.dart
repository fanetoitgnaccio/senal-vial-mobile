import 'package:flutter/material.dart';

/// Paleta e identidad visual corporativa de Señal Vial.
/// Diseñada con alto contraste para legibilidad en terreno bajo luz solar.
class SenalVialColors {
  SenalVialColors._();

  static const Color primary = Color(0xFF0F2A44); // Azul seguridad / asfalto
  static const Color primaryLight = Color(0xFF1D4368);
  static const Color secondary = Color(0xFFF5A623); // Ámbar vial
  static const Color secondaryDark = Color(0xFFC9820B);
  static const Color background = Color(0xFFF4F6F9);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color textPrimary = Color(0xFF17212B);
  static const Color textSecondary = Color(0xFF5A6776);
  static const Color border = Color(0xFFD6DEE6);

  // Estados de conservación
  static const Color estadoBueno = Color(0xFF1B873F);
  static const Color estadoBuenoBg = Color(0xFFE6F4EA);
  static const Color estadoRegular = Color(0xFFB26A00);
  static const Color estadoRegularBg = Color(0xFFFFF4E5);
  static const Color estadoMalo = Color(0xFFC62828);
  static const Color estadoMaloBg = Color(0xFFFDECEA);
}

class SenalVialTheme {
  SenalVialTheme._();

  static ThemeData get lightTheme {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: SenalVialColors.primary,
      primary: SenalVialColors.primary,
      secondary: SenalVialColors.secondary,
      surface: SenalVialColors.surface,
      error: SenalVialColors.estadoMalo,
      brightness: Brightness.light,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: SenalVialColors.background,
      appBarTheme: const AppBarTheme(
        backgroundColor: SenalVialColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: Colors.white,
          fontSize: 20,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.2,
        ),
      ),
      cardTheme: CardThemeData(
        color: SenalVialColors.surface,
        elevation: 1,
        shadowColor: Colors.black.withValues(alpha: 0.08),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: SenalVialColors.border, width: 1),
        ),
        margin: EdgeInsets.zero,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: SenalVialColors.surface,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: SenalVialColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: SenalVialColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: SenalVialColors.primary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: SenalVialColors.estadoMalo, width: 1.5),
        ),
        labelStyle: const TextStyle(color: SenalVialColors.textSecondary),
        hintStyle: const TextStyle(color: Color(0xFF8C98A6)),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: SenalVialColors.primary,
          foregroundColor: Colors.white,
          minimumSize: const Size(double.infinity, 52),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: SenalVialColors.primary,
          minimumSize: const Size(double.infinity, 50),
          side: const BorderSide(color: SenalVialColors.primary, width: 1.5),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: SenalVialColors.primary,
          minimumSize: const Size(48, 48),
          textStyle: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        side: const BorderSide(color: SenalVialColors.border),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: SenalVialColors.secondary,
        foregroundColor: SenalVialColors.primary,
      ),
    );
  }
}
