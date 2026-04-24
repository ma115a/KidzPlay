import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

final ValueNotifier<bool> animationsEnabled = ValueNotifier<bool>(true);

final ValueNotifier<ThemeMode> themeModeNotifier = ValueNotifier<ThemeMode>(
  ThemeMode.system,
);

final ValueNotifier<String> ticTacToeSymbolNotifier = ValueNotifier<String>(
  'X',
);

final ValueNotifier<int> dotsAndBoxesSizeNotifier = ValueNotifier<int>(5);

final ValueNotifier<int> memoryMatchGridSizeNotifier = ValueNotifier<int>(4);

final ValueNotifier<int> simonSaysGridSizeNotifier = ValueNotifier<int>(3);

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

    dotsAndBoxesSizeNotifier.value = _prefs.getInt('dots_and_boxes_size') ?? 5;

    memoryMatchGridSizeNotifier.value = _prefs.getInt('memory_match_size') ?? 4;

    simonSaysGridSizeNotifier.value = _prefs.getInt('simon_says_size') ?? 3;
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

  static void setDotsAndBoxesSize(int value) {
    _prefs.setInt('dots_and_boxes_size', value);
    dotsAndBoxesSizeNotifier.value = value;
  }

  static void setMemoryMatchGridSize(int value) {
    _prefs.setInt('memory_match_size', value);
    memoryMatchGridSizeNotifier.value = value;
  }

  static void setSimonSaysGridSize(int value) {
    _prefs.setInt('simon_says_size', value);
    simonSaysGridSizeNotifier.value = value;
  }
}
