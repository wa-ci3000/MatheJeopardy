import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  static const Color ink = Color(0xFF0A1B52);
  static const Color backgroundTop = Color(0xFF0A1B52);
  static const Color backgroundBottom = Color(0xFF1B4FBF);
  static const Color accent = Color(0xFFFFD60A);
  static const Color card = Color(0xFFF2F6FF);
  static const Color success = Color(0xFF2ECC71);
  static const Color danger = Color(0xFFFF4D6D);

  /// Kategorie-Farben wie im Original-Spielfeld (rot, grün, gelb, blau, lila, pink, orange).
  static const List<Color> categoryPalette = [
    Color(0xFFE53935),
    Color(0xFF43A047),
    Color(0xFFFDD835),
    Color(0xFF039BE5),
    Color(0xFF8E24AA),
    Color(0xFFEC407A),
    Color(0xFFFB8C00),
  ];

  static Color categoryColor(int index) =>
      categoryPalette[index % categoryPalette.length];

  /// Textfarbe, die auf dem Hintergrund gut lesbar ist.
  static Color onColor(Color background) =>
      background.computeLuminance() > 0.45 ? ink : Colors.white;
}

class AppTheme {
  AppTheme._();

  static ThemeData build() {
    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.accent,
      brightness: Brightness.dark,
    ).copyWith(primary: AppColors.accent, onPrimary: AppColors.ink);

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.backgroundTop,
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        foregroundColor: Colors.white,
        titleTextStyle: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w900,
          color: Colors.white,
          letterSpacing: 0.4,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.accent,
          foregroundColor: AppColors.ink,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          textStyle: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
    );
  }
}

/// Blauer Verlauf als Hintergrund aller Screens.
class GameBackground extends StatelessWidget {
  const GameBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AppColors.backgroundTop, AppColors.backgroundBottom],
        ),
      ),
      child: child,
    );
  }
}
