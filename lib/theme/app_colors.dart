import 'package:material_ui/material_ui.dart';

/// Central color palette for MyWorkout.
///
/// Modern fitness identity built around three complementary colors:
/// - [primary]   — energetic emerald green (action, progress, "go")
/// - [secondary] — deep navy (premium, grounding, dark surfaces/text)
/// - [accent]    — warm orange (motivating highlight, sparingly used)
///
/// Neutrals use a cool slate scale so the palette stays clean, minimal and
/// premium rather than monotonous. Status colors ([success], [warning],
/// [error], [info]) cover the remaining semantic states.
class AppColors {
  AppColors._();

  // Brand
  static const Color primary = Color(0xFF059669); // emerald-600
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color secondary = Color(0xFF0F172A); // slate-900 (navy)
  static const Color onSecondary = Color(0xFFFFFFFF);
  static const Color accent = Color(0xFFF97316); // orange-500

  // Neutrals (cool slate)
  static const Color background = Color(0xFFF8FAFC); // slate-50
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceAlt = Color(0xFFF1F5F9); // slate-100
  static const Color border = Color(0xFFE2E8F0); // slate-200

  /// Green outline applied to cards across the app.
  static const Color cardBorder = Color(0xFF40C463);

  // Text
  static const Color textPrimary = Color(0xFF0F172A); // slate-900
  static const Color textSecondary = Color(0xFF475569); // slate-600
  static const Color textMuted = Color(0xFF94A3B8); // slate-400

  // Status
  static const Color success = Color(0xFF22C55E); // green-500
  static const Color warning = Color(0xFFF59E0B); // amber-500
  static const Color error = Color(0xFFEF4444); // red-500
  static const Color info = Color(0xFF3B82F6); // blue-500

  /// Backward-compatible alias for destructive actions.
  static const Color danger = error;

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
  /// Emerald scale aligned with [primary].
  static const List<Color> heatLevels = [
    Color(0xFFE2E8F0), // 0 — no activity
    Color(0xFFA7F3D0), // 1
    Color(0xFF6EE7B7), // 2
    Color(0xFF34D399), // 3
    Color(0xFF059669), // 4+
  ];
}
