import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

/// Animated rounded progress bar.
class ProgressBar extends StatelessWidget {
  final double progress; // 0..1
  final double height;
  final Color color;
  final Color backgroundColor;

  const ProgressBar({
    super.key,
    required this.progress,
    this.height = 8,
    this.color = AppColors.primary,
    this.backgroundColor = AppColors.surfaceAlt,
  });

  @override
  Widget build(BuildContext context) {
    final value = progress.clamp(0.0, 1.0).toDouble();
    return ClipRRect(
      borderRadius: BorderRadius.circular(height / 2),
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: value),
        duration: const Duration(milliseconds: 450),
        curve: Curves.easeOutCubic,
        builder: (context, v, _) {
          return LinearProgressIndicator(
            value: v,
            minHeight: height,
            backgroundColor: backgroundColor,
            valueColor: AlwaysStoppedAnimation<Color>(color),
          );
        },
      ),
    );
  }
}
