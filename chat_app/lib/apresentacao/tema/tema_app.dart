import 'package:chat_app/apresentacao/tema/cores_chat.dart';
import 'package:flutter/material.dart';

class TemaApp {
  TemaApp._();

  static const double raio = 14;

  static ThemeData crieClaro() {
    return _crie(
      brilho: Brightness.light,
      cores: CoresChat.claras,
      primaria: const Color(0xFF0F766E),
      sobrePrimaria: Colors.white,
      fundo: const Color(0xFFF5F8F8),
      texto: const Color(0xFF132226),
      perigo: const Color(0xFFDC2626),
    );
  }

  static ThemeData crieEscuro() {
    return _crie(
      brilho: Brightness.dark,
      cores: CoresChat.escuras,
      primaria: const Color(0xFF2DD4BF),
      sobrePrimaria: const Color(0xFF042F2E),
      fundo: const Color(0xFF0E1315),
      texto: const Color(0xFFE7EEEF),
      perigo: const Color(0xFFF87171),
    );
  }

  static ThemeData _crie({
    required Brightness brilho,
    required CoresChat cores,
    required Color primaria,
    required Color sobrePrimaria,
    required Color fundo,
    required Color texto,
    required Color perigo,
  }) {
    final ColorScheme esquema = ColorScheme(
      brightness: brilho,
      primary: primaria,
      onPrimary: sobrePrimaria,
      primaryContainer: cores.primariaSuave,
      onPrimaryContainer: primaria,
      secondary: primaria,
      onSecondary: sobrePrimaria,
      error: perigo,
      onError: Colors.white,
      surface: fundo,
      onSurface: texto,
      onSurfaceVariant: cores.textoSuave,
      surfaceContainerLowest: cores.superficie,
      surfaceContainerLow: cores.superficie,
      surfaceContainer: cores.superficie,
      surfaceContainerHigh: cores.superficieSecundaria,
      surfaceContainerHighest: cores.superficieSecundaria,
      outline: cores.textoFraco,
      outlineVariant: cores.borda,
    );
    final OutlineInputBorder bordaPadrao = OutlineInputBorder(
      borderRadius: BorderRadius.circular(raio),
      borderSide: BorderSide(color: cores.borda, width: 1.5),
    );
    final ThemeData base = ThemeData(useMaterial3: true, brightness: brilho);

    return base.copyWith(
      colorScheme: esquema,
      scaffoldBackgroundColor: fundo,
      extensions: <ThemeExtension<dynamic>>[cores],
      textTheme: base.textTheme
          .copyWith(
            headlineMedium: base.textTheme.headlineMedium!.copyWith(
              fontSize: 28,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.5,
            ),
            headlineSmall: base.textTheme.headlineSmall!.copyWith(
              fontSize: 26,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.5,
            ),
            titleMedium: base.textTheme.titleMedium!.copyWith(
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          )
          .apply(bodyColor: texto, displayColor: texto),
      appBarTheme: AppBarTheme(
        backgroundColor: fundo,
        foregroundColor: texto,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: base.textTheme.titleLarge!.copyWith(
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: texto,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: cores.superficie,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 15,
        ),
        hintStyle: TextStyle(color: cores.textoFraco),
        prefixIconColor: WidgetStateColor.resolveWith(
          (Set<WidgetState> estados) => estados.contains(WidgetState.focused)
              ? primaria
              : cores.textoFraco,
        ),
        suffixIconColor: cores.textoFraco,
        border: bordaPadrao,
        enabledBorder: bordaPadrao,
        focusedBorder: bordaPadrao.copyWith(
          borderSide: BorderSide(color: primaria, width: 1.5),
        ),
        errorBorder: bordaPadrao.copyWith(
          borderSide: BorderSide(color: perigo, width: 1.5),
        ),
        focusedErrorBorder: bordaPadrao.copyWith(
          borderSide: BorderSide(color: perigo, width: 1.5),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: cores.preenchimento,
          foregroundColor: Colors.white,
          disabledBackgroundColor: cores.preenchimento.withValues(alpha: 0.5),
          disabledForegroundColor: Colors.white,
          minimumSize: const Size.fromHeight(52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(raio),
          ),
          textStyle: base.textTheme.labelLarge!.copyWith(
            fontSize: 15,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: primaria,
          textStyle: base.textTheme.labelLarge!.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: cores.preenchimento,
        foregroundColor: Colors.white,
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: cores.superficie,
        indicatorColor: cores.primariaSuave,
        surfaceTintColor: Colors.transparent,
        height: 68,
        labelTextStyle: WidgetStateProperty.resolveWith(
          (Set<WidgetState> estados) => TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: estados.contains(WidgetState.selected)
                ? primaria
                : cores.textoFraco,
          ),
        ),
        iconTheme: WidgetStateProperty.resolveWith(
          (Set<WidgetState> estados) => IconThemeData(
            color: estados.contains(WidgetState.selected)
                ? primaria
                : cores.textoFraco,
          ),
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: const WidgetStatePropertyAll<Color>(Colors.white),
        trackColor: WidgetStateProperty.resolveWith(
          (Set<WidgetState> estados) => estados.contains(WidgetState.selected)
              ? cores.preenchimento
              : cores.borda,
        ),
        trackOutlineColor: const WidgetStatePropertyAll<Color>(
          Colors.transparent,
        ),
      ),
      dividerTheme: DividerThemeData(
        color: cores.borda,
        space: 1,
        thickness: 1,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: cores.superficie,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(color: primaria),
    );
  }
}
