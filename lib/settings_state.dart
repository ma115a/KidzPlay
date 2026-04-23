import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

final ValueNotifier<bool> animationsEnabled = ValueNotifier<bool>(true);

final ValueNotifier<ThemeMode> themeModeNotifier = ValueNotifier<ThemeMode>(
  ThemeMode.system,
);

final ValueNotifier<String> ticTacToeSymbolNotifier = ValueNotifier<String>(
  'X',
);

class AppSettings {
  static late SharedPreferences _prefs;

  static Future init() async {
    _prefs = await SharedPreferences.getInstance();
    animationsEnabled.value = _prefs.getBool('animations_enabled') ?? false;

    String savedTheme = _prefs.getString('theme_mode') ?? 'system';
    themeModeNotifier.value = ThemeMode.values.firstWhere(
      (e) => e.name == savedTheme,
      orElse: () => ThemeMode.system,
    );

    ticTacToeSymbolNotifier.value =
        _prefs.getString('tic_tac_toe_symbol') ?? 'X';
  }

  static void setAnimationsEnabled(bool value) {
    _prefs.setBool('animations_enabled', value);
    animationsEnabled.value = value;
  }

  static void setThemeMode(ThemeMode mode) {
    _prefs.setString('theme_mode', mode.name);
    themeModeNotifier.value = mode;
  }

  static void setTicTacToeSymbol(String value) {
    _prefs.setString('tic_tac_toe_symbol', value);
    ticTacToeSymbolNotifier.value = value;
  }
}
