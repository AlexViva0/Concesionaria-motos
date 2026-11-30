import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Colores y tipografía de toda la app, en versión clara y oscura.
class TemaApp {
  static const Color rojo = Color(0xFFD62828);

  static ThemeData claro() => _crear(Brightness.light);

  static ThemeData oscuro() => _crear(Brightness.dark);

  static ThemeData _crear(Brightness brillo) {
    final colores = ColorScheme.fromSeed(
      seedColor: rojo,
      brightness: brillo,
      primary: brillo == Brightness.light ? rojo : const Color(0xFFFF6B5E),
    );
    // Poppins (Google Fonts) es la tipografía de toda la app.
    final base = ThemeData(
      colorScheme: colores,
      useMaterial3: true,
      fontFamily: GoogleFonts.poppins().fontFamily,
    );
    return base.copyWith(
      appBarTheme: AppBarTheme(
        centerTitle: false,
        backgroundColor: colores.surface,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: GoogleFonts.poppins(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: colores.onSurface,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        clipBehavior: Clip.antiAlias,
        color: colores.surfaceContainerLow,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colores.surfaceContainerHighest.withValues(alpha: 0.5),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: colores.primary, width: 2),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
