import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// ============================================================================
/// TEMA VISUAL DE BOLTRAIN DRIVE  (negro + dorado, estética "lujo democratizado")
/// ----------------------------------------------------------------------------
/// Centraliza TODA la paleta y los estilos. El resto de la app debe leer los
/// colores desde aqui (AppColors) para mantener consistencia y poder cambiar
/// la identidad visual en un solo lugar.
/// ============================================================================

/// Colores base del proyecto.
class AppColors {
  AppColors._(); // constructor privado: esta clase es solo un contenedor de constantes

  // --- Fondos ---
  /// Fondo principal. Evitamos negro puro (#000000) para que no se vea plano
  /// en pantallas OLED.
  static const Color background = Color(0xFF0B0B0B);

  /// Superficie de tarjetas / contenedores (un poco mas claro que el fondo).
  static const Color surface = Color(0xFF121212);

  // --- Dorado (color de acento). Elegimos el dorado clasico y lo mantenemos. ---
  static const Color gold = Color(0xFFD4AF37);

  /// Variante mas apagada del dorado (para estados deshabilitados/sutiles).
  static const Color goldMuted = Color(0xFFC9A227);

  // --- Texto ---
  /// Texto principal: gris muy claro sobre fondo negro.
  static const Color textPrimary = Color(0xFFF5F5F5);

  /// Texto secundario / deshabilitado: gris medio.
  static const Color textSecondary = Color(0xFF8A8A8A);

  // --- Estados ---
  /// Indicador inactivo (punto gris cuando NO transmite).
  static const Color inactive = Color(0xFF8A8A8A);
}

/// Construye el [ThemeData] de la app a partir de [AppColors].
class AppTheme {
  AppTheme._();

  static ThemeData get dark {
    // Tipografia geometrica/moderna: Poppins desde Google Fonts.
    final TextTheme baseText = GoogleFonts.poppinsTextTheme(
      ThemeData.dark().textTheme,
    ).apply(
      bodyColor: AppColors.textPrimary,
      displayColor: AppColors.textPrimary,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.background,

      // Esquema de color derivado del dorado, sobre base oscura.
      colorScheme: const ColorScheme.dark(
        primary: AppColors.gold,
        onPrimary: Colors.black, // texto negro sobre botones dorados (alto contraste)
        secondary: AppColors.goldMuted,
        surface: AppColors.surface,
        onSurface: AppColors.textPrimary,
        background: AppColors.background,
        onBackground: AppColors.textPrimary,
      ),

      textTheme: baseText.copyWith(
        // Titulos en peso bold.
        titleLarge: baseText.titleLarge?.copyWith(fontWeight: FontWeight.w700),
        titleMedium: baseText.titleMedium?.copyWith(fontWeight: FontWeight.w600),
        // Cuerpo en peso regular.
        bodyMedium: baseText.bodyMedium?.copyWith(color: AppColors.textPrimary),
      ),

      // AppBar plano, sin sombras pesadas.
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        centerTitle: true,
      ),

      // Tarjetas: fondo surface con borde dorado sutil.
      cardTheme: CardThemeData(
        color: AppColors.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: AppColors.gold, width: 1),
        ),
      ),

      // Campos de texto (login): borde dorado al enfocar.
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surface,
        hintStyle: const TextStyle(color: AppColors.textSecondary),
        labelStyle: const TextStyle(color: AppColors.textSecondary),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.textSecondary, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.gold, width: 2),
        ),
      ),

      // Boton primario (Iniciar viaje): fondo dorado, texto negro, look plano.
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.gold,
          foregroundColor: Colors.black,
          elevation: 0,
          padding: const EdgeInsets.symmetric(vertical: 16),
          textStyle: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
            fontSize: 16,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),

      // Boton secundario (Finalizar viaje): contorno dorado sobre negro.
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.gold,
          side: const BorderSide(color: AppColors.gold, width: 1.5),
          padding: const EdgeInsets.symmetric(vertical: 16),
          textStyle: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
            fontSize: 16,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }
}
