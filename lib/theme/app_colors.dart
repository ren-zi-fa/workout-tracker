import 'package:material_ui/material_ui.dart';

/// Central color palette for RepTrack.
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
  static const List<Color> heatLevels = [
    Color(0xFFEDEDED), // 0 — no activity
    Color(0xFFD4D4D8), // 1
    Color(0xFFA1A1AA), // 2
    Color(0xFF52525B), // 3
    Color(0xFF18181B), // 4+
  ];
}
