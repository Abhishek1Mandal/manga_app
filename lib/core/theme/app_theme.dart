import 'package:flutter/material.dart';

abstract final class AppTheme {
  static const seed = Color(0xFF7656A8);

  static ThemeData get light => _build(Brightness.light, pureBlack: false);
  static ThemeData get dark => _build(Brightness.dark, pureBlack: false);
  static ThemeData get black => _build(Brightness.dark, pureBlack: true);

  static ThemeData _build(Brightness brightness, {required bool pureBlack}) {
    final scheme = ColorScheme.fromSeed(
      seedColor: seed,
      brightness: brightness,
      surface: pureBlack ? Colors.black : null,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: pureBlack ? Colors.black : scheme.surface,
      appBarTheme: const AppBarTheme(centerTitle: false),
      cardTheme: CardThemeData(
        elevation: 0,
        color: pureBlack ? const Color(0xFF101010) : scheme.surfaceContainerLow,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: pureBlack ? Colors.black : scheme.surface,
        indicatorColor: scheme.secondaryContainer,
      ),
    );
  }
}
