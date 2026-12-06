import 'package:flutter/material.dart';

class AppColores {
  static const Color verdePortal = Color(0xFF97CE4C);
  static const Color verdeBrillo = Color(0xFFBFF35B);
  static const Color cianRick = Color(0xFF44C1D6);
  static const Color amarilloMorty = Color(0xFFF0E14A);
  static const Color azulMorty = Color(0xFF3F6FB0);

  static const Color espacio = Color(0xFF0B1220);
  static const Color superficie = Color(0xFF141E2E);
  static const Color superficieAlta = Color(0xFF1C2A3E);
  static const Color borde = Color(0xFF2A3B52);

  static const Color texto = Color(0xFFE8F1E4);
  static const Color textoSuave = Color(0xFF9DB0C4);

  static const Color vivo = Color(0xFF55CC44);
  static const Color muerto = Color(0xFFE5533D);
  static const Color desconocido = Color(0xFF9E9E9E);
}

class AppTema {
  static const double radio = 16;

  static ThemeData get oscuro {
    const esquema = ColorScheme.dark(
      primary: AppColores.verdePortal,
      onPrimary: AppColores.espacio,
      secondary: AppColores.cianRick,
      onSecondary: AppColores.espacio,
      tertiary: AppColores.amarilloMorty,
      onTertiary: AppColores.espacio,
      surface: AppColores.superficie,
      onSurface: AppColores.texto,
      surfaceContainerHighest: AppColores.superficieAlta,
      onSurfaceVariant: AppColores.textoSuave,
      outline: AppColores.textoSuave,
      outlineVariant: AppColores.borde,
      error: AppColores.muerto,
      onError: Colors.white,
    );

    final bordeCampo = OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: AppColores.borde),
    );

    final base = ThemeData(useMaterial3: true, colorScheme: esquema);

    return base.copyWith(
      scaffoldBackgroundColor: AppColores.espacio,
      textTheme: base.textTheme.apply(
        bodyColor: AppColores.texto,
        displayColor: AppColores.texto,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColores.espacio,
        foregroundColor: AppColores.texto,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: AppColores.verdePortal,
          fontSize: 22,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.3,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColores.superficie,
        surfaceTintColor: Colors.transparent,
        indicatorColor: AppColores.verdePortal.withValues(alpha: 0.18),
        height: 68,
        iconTheme: WidgetStateProperty.resolveWith(
          (estados) => IconThemeData(
            color: estados.contains(WidgetState.selected)
                ? AppColores.verdePortal
                : AppColores.textoSuave,
          ),
        ),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (estados) => TextStyle(
            fontSize: 11,
            fontWeight: estados.contains(WidgetState.selected)
                ? FontWeight.w700
                : FontWeight.w500,
            color: estados.contains(WidgetState.selected)
                ? AppColores.verdePortal
                : AppColores.textoSuave,
          ),
        ),
      ),
      cardTheme: CardThemeData(
        color: AppColores.superficie,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radio),
          side: const BorderSide(color: AppColores.borde),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColores.superficie,
        prefixIconColor: AppColores.textoSuave,
        suffixIconColor: AppColores.textoSuave,
        labelStyle: const TextStyle(color: AppColores.textoSuave),
        hintStyle: const TextStyle(color: AppColores.textoSuave),
        border: bordeCampo,
        enabledBorder: bordeCampo,
        focusedBorder: bordeCampo.copyWith(
          borderSide: const BorderSide(color: AppColores.verdePortal, width: 2),
        ),
        errorBorder: bordeCampo.copyWith(
          borderSide: const BorderSide(color: AppColores.muerto),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColores.verdePortal,
          foregroundColor: AppColores.espacio,
          disabledBackgroundColor: AppColores.superficieAlta,
          disabledForegroundColor: AppColores.textoSuave,
          minimumSize: const Size(64, 50),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColores.cianRick,
          minimumSize: const Size(64, 48),
          side: const BorderSide(color: AppColores.cianRick),
          textStyle: const TextStyle(fontWeight: FontWeight.w600),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: AppColores.cianRick),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: AppColores.verdePortal,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColores.superficieAlta,
        contentTextStyle: const TextStyle(color: AppColores.texto),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: AppColores.superficieAlta,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      listTileTheme: const ListTileThemeData(iconColor: AppColores.textoSuave),
      dividerTheme: const DividerThemeData(color: AppColores.borde, space: 1),
    );
  }
}
