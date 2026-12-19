import 'package:material_ui/material_ui.dart';

/// Central color palette for MyWorkout.
///
/// Clean, minimalist light palette:
/// - [background]  — app canvas (near-white)
/// - [surface]     — cards (white)
/// - [accent]      — primary near-black
class AppColors {
  AppColors._();

  static const Color background = Color(0xFFFAFAF9);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceAlt = Color(0xFFF4F4F5);
  static const Color border = Color(0xFFE7E5E4);

  static const Color accent = Color(0xFF18181B);
  static const Color accentDark = Color(0xFF09090B);

  static const Color textPrimary = Color(0xFF18181B);
  static const Color textSecondary = Color(0xFF71717A);
  static const Color textMuted = Color(0xFFA1A1AA);

  static const Color danger = Color(0xFFDC2626);

  /// Heatmap cell colors. Index 0 = no activity, 4 = maximum activity.
  /// Green scale modeled after GitHub's contribution graph.
  static const List<Color> heatLevels = [
    Color(0xFFEBEDF0), // 0 — no activity
    Color(0xFF9BE9A8), // 1
    Color(0xFF40C463), // 2
    Color(0xFF30A14E), // 3
    Color(0xFF216E39), // 4+
  ];
}
