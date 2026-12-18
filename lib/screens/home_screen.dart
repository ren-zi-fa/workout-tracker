import 'package:material_ui/material_ui.dart';

import '../models/workout.dart';
import '../theme/app_colors.dart';
import '../utils/formatters.dart';
import '../widgets/app_scope.dart';
import '../widgets/contribution_heatmap.dart';
import '../widgets/section_header.dart';
import '../widgets/workout_card.dart';
import 'add_workout_screen.dart';
import 'workout_detail_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final repo = AppScope.of(context);
    final now = DateTime.now();
    final today = normalizeDay(now);

    final todaysWorkouts = repo.workoutsForDay(now);

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 96),
        children: [
          Text(
            formatDateLong(now),
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
          ),
          const SizedBox(height: 24),
          ContributionHeatmap(activityByDay: repo.heatmapData()),
          const SizedBox(height: 24),
          SectionHeader(
            title: 'Latihan Hari Ini',
            subtitle: '${todaysWorkouts.length} terjadwal',
          ),
          const SizedBox(height: 12),
          if (todaysWorkouts.isEmpty)
            _EmptyToday(onAdd: () => _openAdd(context))
          else
            ...todaysWorkouts.map((w) {
              final exercise = repo.exerciseFor(w);
              if (exercise == null) return const SizedBox.shrink();
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: WorkoutCard(
                  workout: w,
                  exercise: exercise,
                  log: repo.logFor(w.id, today),
                  onTap: () => _openDetail(context, w, today),
                  onEdit: () => _openEdit(context, w),
                  onComplete: () => _complete(context, w, today),
                ),
              );
            }),
        ],
      ),
    );
  }

  void _complete(BuildContext context, Workout w, DateTime day) {
    final repo = AppScope.of(context);
    final exercise = repo.exerciseFor(w);
    repo.recordLog(w, day, w.totalTarget, completed: true);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${exercise?.name ?? "Latihan"} selesai 🎉')),
    );
  }

  void _openDetail(BuildContext context, Workout w, DateTime day) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => WorkoutDetailScreen(workout: w, day: day)),
    );
  }

  void _openEdit(BuildContext context, Workout w) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => AddWorkoutScreen(workout: w)),
    );
  }

  void _openAdd(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const AddWorkoutScreen()),
    );
  }
}

class _EmptyToday extends StatelessWidget {
  final VoidCallback onAdd;

  const _EmptyToday({required this.onAdd});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Icon(Icons.self_improvement, size: 40, color: AppColors.textMuted),
            const SizedBox(height: 12),
            Text(
              'Tidak ada latihan terjadwal hari ini',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
            ),
            const SizedBox(height: 6),
            Text(
              'Ketuk + untuk menambah latihan ke rencana Anda.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.textSecondary,
                  ),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: onAdd,
              icon: const Icon(Icons.add),
              label: const Text('Tambah Latihan'),
            ),
          ],
        ),
      ),
    );
  }
}
