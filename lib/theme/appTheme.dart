import 'package:flutter/material.dart';

/// Configuración centralizada de colores, tipografía y estilos de widgets.
/// Facilita el mantenimiento y evita repetir código en cada pantalla.
class AppTheme {
  // Paleta de colores VESPERA
  static const Color fondo = Color(0xFF0B0D12);
  static const Color tarjeta = Color(0xFF161922);
  static const Color primario = Color(0xFFE51937);

  // Estilos de texto reutilizables
  static const TextStyle tituloHero = TextStyle(
    fontSize: 38,
    fontWeight: FontWeight.w800,
    height: 1.1,
    color: Colors.white,
  );

  static const TextStyle tituloSeccion = TextStyle(
    fontSize: 22,
    fontWeight: FontWeight.bold,
    color: Colors.white,
  );

  static const TextStyle subtitulo = TextStyle(
    fontSize: 14,
    height: 1.4,
    color: Colors.white70,
  );

  // Estilo global para botones principales (rojos)
  static final ButtonStyle botonPrimario = ElevatedButton.styleFrom(
    backgroundColor: primario,
    foregroundColor: Colors.white,
    minimumSize: const Size(double.infinity, 52),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    elevation: 0,
    textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
  );

  // Estilo global para botones secundarios (borde sutil)
  static final ButtonStyle botonSecundario = OutlinedButton.styleFrom(
    foregroundColor: Colors.white,
    minimumSize: const Size(double.infinity, 52),
    side: BorderSide(color: Colors.white.withValues(alpha: 0.25)),
    backgroundColor: tarjeta.withValues(alpha: 0.75),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
  );

  /// Decoración estándar para los campos de texto (TextField).
  static InputDecoration inputDecoracion({
    required String etiqueta,
    required IconData icono,
    String? sugerencia,
    Widget? sufijo,
  }) {
    return InputDecoration(
      labelText: etiqueta,
      hintText: sugerencia,
      labelStyle: const TextStyle(color: Colors.white70),
      hintStyle: const TextStyle(color: Colors.white30),
      prefixIcon: Icon(icono, color: Colors.white60),
      suffixIcon: sufijo,
      filled: true,
      fillColor: tarjeta,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: primario, width: 1.5),
      ),
    );
  }

  /// Tema general de la aplicación.
  static ThemeData get temaOscuro => ThemeData(
    brightness: Brightness.dark,
    scaffoldBackgroundColor: fondo,
    primaryColor: primario,
    colorScheme: const ColorScheme.dark(primary: primario, surface: tarjeta),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      centerTitle: true,
    ),
    useMaterial3: true,
  );
}
