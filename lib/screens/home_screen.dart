import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:material_ui/material_ui.dart';

import '../models/workout.dart';
import '../services/sound_service.dart';
import '../theme/app_colors.dart';
import '../utils/formatters.dart';
import '../widgets/app_scope.dart';
import '../widgets/contribution_heatmap.dart';
import '../widgets/reminder.dart';
import '../widgets/section_header.dart';
import '../widgets/share_sheet.dart';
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
            trailing: todaysWorkouts.isEmpty
                ? null
                : IconButton(
                    onPressed: () => _openShare(context, today),
                    icon: const FaIcon(
                      FontAwesomeIcons.shareNodes,
                      color: AppColors.greenDeep,
                    ),
                    tooltip: 'Bagikan',
                  ),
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
                child: Dismissible(
                  key: ValueKey(w.id),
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
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  onDismissed: (_) => _delete(context, w),
                  confirmDismiss: (_) => _confirmDelete(context, w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      WorkoutCard(
                        workout: w,
                        exercise: exercise,
                        log: repo.logFor(w.id, today),
                        onTap: () => _openDetail(context, w, today),
                        onComplete: () => _complete(context, w, today),
                      ),
                      ReminderButton(
                        workout: w,
                        onTap: () => showWorkoutReminder(context, w),
                      ),
                    ],
                  ),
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
    SoundService.instance.select();
    repo.recordLog(w, day, w.target, completed: true);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.celebration, color: Colors.white, size: 20),
            const SizedBox(width: 8),
            Expanded(child: Text('${exercise?.name ?? "Latihan"} selesai')),
          ],
        ),
      ),
    );
  }

  void _delete(BuildContext context, Workout w) {
    final repo = AppScope.of(context);
    final exercise = repo.exerciseFor(w);
    SoundService.instance.delete();
    repo.deleteWorkout(w.id);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${exercise?.name ?? "Latihan"} dihapus')),
    );
  }

  /// Asks for confirmation before a workout is permanently removed.
  Future<bool> _confirmDelete(BuildContext context, Workout w) async {
    final repo = AppScope.of(context);
    final exercise = repo.exerciseFor(w);
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Hapus latihan?'),
        content: Text(
          '"${exercise?.name ?? "Latihan"}" akan dihapus dari rencana Anda.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text(
              'Hapus',
              style: TextStyle(color: AppColors.danger),
            ),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  void _openDetail(BuildContext context, Workout w, DateTime day) {
    SoundService.instance.tap();
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => WorkoutDetailScreen(workout: w, day: day),
      ),
    );
  }

  void _openAdd(BuildContext context) {
    SoundService.instance.tap();
    Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => const AddWorkoutScreen()));
  }

  void _openShare(BuildContext context, DateTime day) {
    SoundService.instance.tap();
    final repo = AppScope.of(context);
    ShareSheet.show(context, repo.todaySummary(day));
  }
}

class _EmptyToday extends StatelessWidget {
  final VoidCallback onAdd;

  const _EmptyToday({required this.onAdd});

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: AppColors.cardBorder),
      ),
      child: Ink(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppColors.surface, AppColors.greenSoft],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              Container(
                width: 72,
                height: 72,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [AppColors.greenMist, AppColors.greenLight],
                  ),
                  border: Border.all(color: AppColors.green, width: 1.2),
                ),
                child: const FaIcon(
                  FontAwesomeIcons.dumbbell,
                  size: 30,
                  color: AppColors.greenDeep,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'Tidak ada latihan terjadwal hari ini',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Ketuk + untuk menambah latihan ke rencana Anda.',
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: AppColors.textSecondary),
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: onAdd,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.greenDeep,
                ),
                icon: const FaIcon(FontAwesomeIcons.plus),
                label: const Text('Tambah Latihan'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
