import 'package:material_ui/material_ui.dart';

import '../models/activity_log.dart';
import '../models/exercise.dart';
import '../models/workout.dart';
import '../theme/app_colors.dart';
import 'exercise_illustration.dart';
import 'progress_bar.dart';

/// A card for a workout scheduled on a given day, showing its sprite, target,
/// progress and complete action.
class WorkoutCard extends StatelessWidget {
  final Workout workout;
  final Exercise exercise;
  final ActivityLog? log;
  final VoidCallback onTap;
  final VoidCallback onComplete;
  final VoidCallback onEdit;

  const WorkoutCard({
    super.key,
    required this.workout,
    required this.exercise,
    required this.log,
    required this.onTap,
    required this.onComplete,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    final value = log?.value ?? 0.0;
    // Persentase dihitung terhadap total seluruh set (set × rep per set).
    final progress = workout.totalTarget <= 0
        ? 0.0
        : (value / workout.totalTarget).clamp(0.0, 1.0).toDouble();
    final completed = log?.completed ?? false;
    final pct = (progress * 100).round();

    return Card(
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(
          color: completed ? AppColors.green : AppColors.cardBorder,
          width: completed ? 1.4 : 1,
        ),
      ),
      child: Ink(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: completed
                ? const [AppColors.greenSoft, AppColors.greenMist]
                : const [AppColors.surface, AppColors.greenSoft],
          ),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  width: 60,
                  height: 60,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(18),
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [AppColors.greenSoft, AppColors.greenMist],
                    ),
                    border: Border.all(color: AppColors.greenLight),
                  ),
                  child: ExerciseIllustration(asset: exercise.asset, size: 46),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              exercise.name,
                              style: Theme.of(context).textTheme.titleMedium
                                  ?.copyWith(
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textPrimary,
                                  ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (completed) const _DoneBadge(),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Target: ${workout.targetLabel}',
                        style: Theme.of(context).textTheme.bodySmall
                            ?.copyWith(color: AppColors.textSecondary),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Selesai: ${workout.doneLabel(value)}',
                        style: Theme.of(context).textTheme.bodySmall
                            ?.copyWith(color: AppColors.textSecondary),
                      ),
                      const SizedBox(height: 12),
                      ProgressBar(
                        progress: progress,
                        color: completed
                            ? AppColors.greenDeep
                            : AppColors.green,
                        backgroundColor: completed
                            ? AppColors.greenLight
                            : AppColors.greenMist,
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Text(
                            '$pct%',
                            style: Theme.of(context).textTheme.titleSmall
                                ?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  color: completed
                                      ? AppColors.greenDeep
                                      : AppColors.green,
                                ),
                          ),
                          const Spacer(),
                          _RoundAction(
                            icon: Icons.edit_outlined,
                            onTap: onEdit,
                          ),
                          const SizedBox(width: 8),
                          _RoundAction(
                            icon: Icons.check,
                            onTap: (completed || progress < 1.0)
                                ? null
                                : onComplete,
                            filled: completed,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RoundAction extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;
  final bool filled;

  const _RoundAction({required this.icon, this.onTap, this.filled = false});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      customBorder: const CircleBorder(),
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: filled
              ? AppColors.greenDeep
              : AppColors.green.withValues(alpha: 0.16),
          shape: BoxShape.circle,
        ),
        child: Icon(
          icon,
          size: 20,
          color: filled ? Colors.white : AppColors.greenDeep,
        ),
      ),
    );
  }
}

class _DoneBadge extends StatelessWidget {
  const _DoneBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.green.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.greenLight),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.check, size: 13, color: AppColors.greenDeep),
          SizedBox(width: 3),
          Text(
            'Selesai',
            style: TextStyle(
              color: AppColors.greenDeep,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
