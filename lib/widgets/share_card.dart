import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:material_ui/material_ui.dart';

import '../models/today_summary.dart';
import '../theme/app_colors.dart';
import '../utils/formatters.dart';
import 'exercise_illustration.dart';

part 'share_card_body.dart';
part 'share_card_footer.dart';
part 'share_card_header.dart';

/// A static 9:16 (360×640 logical) card that summarizes today's workouts.
///
/// Wrapped in a [RepaintBoundary] so it can be rasterized to PNG for sharing.
/// Rendered at 3x pixel ratio elsewhere, producing a 1080×1920 image.
class WorkoutShareCard extends StatelessWidget {
  final TodaySummary summary;
  final GlobalKey boundaryKey;

  const WorkoutShareCard({
    super.key,
    required this.summary,
    required this.boundaryKey,
  });

  static const double _width = 360;
  static const double _height = 640;

  /// Maximum number of individual workout tiles rendered on the card; any
  /// remainder is collapsed into a "+N lainnya" line. Tiles are laid out in a
  /// two-column grid so many more workouts fit without overflowing the card.
  static const int _maxItems = 10;

  @override
  Widget build(BuildContext context) {
    final visibleItems = summary.items.take(_maxItems).toList();
    final hiddenCount = summary.items.length - visibleItems.length;

    return RepaintBoundary(
      key: boundaryKey,
      child: Container(
        width: _width,
        height: _height,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppColors.greenDeep, AppColors.green, AppColors.teal],
            stops: [0.0, 0.62, 1.0],
          ),
        ),
        child: Stack(
          children: [
            Positioned(
              top: -80,
              right: -60,
              child: Container(
                width: 220,
                height: 220,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.09),
                ),
              ),
            ),
            Positioned(
              top: 70,
              right: -36,
              child: Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.06),
                ),
              ),
            ),
            Positioned(
              bottom: -110,
              left: -80,
              child: Container(
                width: 250,
                height: 250,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.greenLight.withValues(alpha: 0.22),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _Header(date: summary.date),
                  const SizedBox(height: 14),
                  _Hero(summary: summary),
                  const SizedBox(height: 12),
                  _Stats(summary: summary),
                  const SizedBox(height: 12),
                  Expanded(
                    child: _DetailCard(
                      summary: summary,
                      visibleItems: visibleItems,
                      hiddenCount: hiddenCount,
                    ),
                  ),
                  const SizedBox(height: 8),
                  _Footer(profileName: summary.profileName),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
