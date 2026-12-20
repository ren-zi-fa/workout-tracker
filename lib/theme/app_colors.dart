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

  /// Green outline applied to cards across the app.
  static const Color cardBorder = Color(0xFF40C463);

  static const Color accent = Color(0xFF18181B);

  static const Color textPrimary = Color(0xFF18181B);
  static const Color textSecondary = Color(0xFF71717A);
  static const Color textMuted = Color(0xFFA1A1AA);

  static const Color danger = Color(0xFFDC2626);

  /// Vibrant accents for icons and highlights.
  static const Color blue = Color(0xFF3B82F6);
  static const Color green = Color(0xFF22C55E);
  static const Color orange = Color(0xFFF97316);
  static const Color purple = Color(0xFF8B5CF6);
  static const Color teal = Color(0xFF14B8A6);

  /// Bright green tones used for card backgrounds, borders and highlights.
  static const Color greenSoft = Color(0xFFF0FDF4);
  static const Color greenMist = Color(0xFFDCFCE7);
  static const Color greenLight = Color(0xFFBBF7D0);
  static const Color greenDeep = Color(0xFF15803D);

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
