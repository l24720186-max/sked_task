import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app_theme.dart';

/// Preferencias visuales (modo claro/oscuro y paleta de acento).
/// Se guardan aparte de los datos académicos: no forman parte del respaldo.
class ThemeController extends ChangeNotifier {
  static const String _keyThemeMode = 'sked_task_theme_mode';
  static const String _keyPalette = 'sked_task_palette';

  ThemeMode _themeMode = ThemeMode.system;
  AppPalette _palette = AppTheme.palettes.first;

  ThemeMode get themeMode => _themeMode;
  AppPalette get palette => _palette;

  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final modeName = prefs.getString(_keyThemeMode);
      _themeMode = ThemeMode.values.firstWhere(
        (m) => m.name == modeName,
        orElse: () => ThemeMode.system,
      );
      _palette = AppTheme.paletteById(prefs.getString(_keyPalette));
      notifyListeners();
    } catch (e) {
      debugPrint('Error al cargar preferencias de tema: $e');
    }
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    if (mode == _themeMode) return;
    _themeMode = mode;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyThemeMode, mode.name);
  }

  Future<void> setPalette(AppPalette palette) async {
    if (palette.id == _palette.id) return;
    _palette = palette;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyPalette, palette.id);
  }
}
