import 'package:flutter/material.dart';

/// Paleta de acento disponible para la aplicación. Cada una genera
/// su versión clara y oscura a partir del mismo color semilla.
class AppPalette {
  final String id;
  final String name;
  final Color seed;

  const AppPalette({required this.id, required this.name, required this.seed});
}

class AppTheme {
  AppTheme._();

  static const List<AppPalette> palettes = [
    AppPalette(id: 'azul', name: 'Azul', seed: Color(0xFF2F6FED)),
    AppPalette(id: 'indigo', name: 'Índigo', seed: Color(0xFF5B5BD6)),
    AppPalette(id: 'turquesa', name: 'Turquesa', seed: Color(0xFF0E9384)),
    AppPalette(id: 'verde', name: 'Verde', seed: Color(0xFF3B8F4A)),
    AppPalette(id: 'ambar', name: 'Ámbar', seed: Color(0xFFD08700)),
    AppPalette(id: 'coral', name: 'Coral', seed: Color(0xFFE0583A)),
    AppPalette(id: 'rosa', name: 'Rosa', seed: Color(0xFFD6458B)),
    AppPalette(id: 'lavanda', name: 'Lavanda', seed: Color(0xFF8A5CD6)),
  ];

  static AppPalette paletteById(String? id) =>
      palettes.firstWhere((p) => p.id == id, orElse: () => palettes.first);

  /// Superficies del modo claro: tonos crema/gris muy suaves en lugar de
  /// blanco puro, ligeramente teñidos con el color de acento.
  static const Color _lightBase = Color(0xFFF4F2ED);

  static Color _tint(Color base, Color seed, double amount) =>
      Color.alphaBlend(seed.withValues(alpha: amount), base);

  static ColorScheme colorSchemeFor(AppPalette palette, Brightness brightness) {
    final scheme = ColorScheme.fromSeed(
      seedColor: palette.seed,
      brightness: brightness,
    );
    if (brightness == Brightness.dark) return scheme;

    final seed = palette.seed;
    return scheme.copyWith(
      surface: _tint(_lightBase, seed, 0.03),
      surfaceBright: _tint(const Color(0xFFF8F6F2), seed, 0.03),
      surfaceDim: _tint(const Color(0xFFE2E0DA), seed, 0.04),
      surfaceContainerLowest: _tint(const Color(0xFFF9F8F4), seed, 0.02),
      surfaceContainerLow: _tint(const Color(0xFFF0EEE9), seed, 0.04),
      surfaceContainer: _tint(const Color(0xFFEBE9E3), seed, 0.05),
      surfaceContainerHigh: _tint(const Color(0xFFE6E4DE), seed, 0.05),
      surfaceContainerHighest: _tint(const Color(0xFFE0DED8), seed, 0.06),
    );
  }

  /// Fuente incluida en `assets/fonts` y declarada en `pubspec.yaml`. Al estar
  /// cargada desde el inicio, los textos se miden bien y funciona sin internet.
  static const String fontFamily = 'PlusJakartaSans';

  static ThemeData build(AppPalette palette, Brightness brightness) {
    final colorScheme = colorSchemeFor(palette, brightness);
    final isDark = brightness == Brightness.dark;
    final cardColor = isDark
        ? colorScheme.surfaceContainerLow
        : colorScheme.surfaceContainerLowest;
    final text = ThemeData(
      brightness: brightness,
      fontFamily: fontFamily,
    ).textTheme;

    final buttonShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(14),
    );
    final buttonText = text.labelLarge?.copyWith(
      fontSize: 14,
      fontWeight: FontWeight.w600,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: colorScheme.surface,
      canvasColor: colorScheme.surface,
      cardColor: cardColor,
      fontFamily: fontFamily,
      textTheme: text,
      cardTheme: CardThemeData(
        color: cardColor,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: colorScheme.outlineVariant.withValues(alpha: 0.5),
          ),
        ),
      ),
      // Solo se define `border`: Material calcula el color según el estado y
      // los campos con `InputBorder.none` siguen sin borde.
      inputDecorationTheme: InputDecorationThemeData(
        filled: true,
        fillColor: isDark
            ? colorScheme.surfaceContainerHighest.withValues(alpha: 0.4)
            : colorScheme.surfaceContainerLowest,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
        visualDensity: VisualDensity.standard,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          shape: buttonShape,
          textStyle: buttonText,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          shape: buttonShape,
          textStyle: buttonText,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(shape: buttonShape, textStyle: buttonText),
      ),
      dialogTheme: DialogThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return text.labelMedium?.copyWith(
            fontSize: 12,
            fontWeight: selected ? FontWeight.bold : FontWeight.w500,
            color: selected
                ? colorScheme.onSurface
                : colorScheme.onSurfaceVariant,
          );
        }),
      ),
    );
  }
}
