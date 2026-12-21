import 'package:material_ui/material_ui.dart';

import '../models/activity_log.dart';
import '../models/exercise.dart';
import '../models/workout.dart';
import '../theme/app_colors.dart';
import 'reminder.dart';
import 'workout_card.dart';

/// A swipable workout row: the [WorkoutCard] plus its reminder button, wrapped
/// in a [Dismissible] with the standard "Hapus" background.
///
/// Shared by the home and schedule screens so they render and delete workouts
/// identically.
class WorkoutListItem extends StatelessWidget {
  final Workout workout;
  final Exercise exercise;
  final ActivityLog? log;
  final VoidCallback onTap;
  final VoidCallback onComplete;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final Future<bool> Function() onConfirmDelete;

  const WorkoutListItem({
    super.key,
    required this.workout,
    required this.exercise,
    required this.log,
    required this.onTap,
    required this.onComplete,
    required this.onEdit,
    required this.onDelete,
    required this.onConfirmDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: ValueKey(workout.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          color: AppColors.danger,
          borderRadius: BorderRadius.circular(20),
        ),
        child: const Text(
          'Hapus',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
        ),
      ),
      onDismissed: (_) => onDelete(),
      confirmDismiss: (_) => onConfirmDelete(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          WorkoutCard(
            workout: workout,
            exercise: exercise,
            log: log,
            onTap: onTap,
            onComplete: onComplete,
            onEdit: onEdit,
          ),
          ReminderButton(
            workout: workout,
            onTap: () => showWorkoutReminder(context, workout),
          ),
        ],
      ),
    );
  }
}
