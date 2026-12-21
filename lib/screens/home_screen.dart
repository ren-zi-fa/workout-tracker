import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:material_ui/material_ui.dart';

import '../feature_tour/feature_tour_keys.dart';
import '../feature_tour/feature_tour_showcase.dart';
import '../models/workout.dart';
import '../services/sound_service.dart';
import '../theme/app_colors.dart';
import '../utils/formatters.dart';
import '../widgets/app_notification.dart';
import '../widgets/app_scope.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/contribution_heatmap.dart';
import '../widgets/empty_state_card.dart';
import '../widgets/section_header.dart';
import '../widgets/share_sheet.dart';
import '../widgets/workout_list_item.dart';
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
          showcaseTarget(
            FeatureTourKeys.homeSection,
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
          ),
          const SizedBox(height: 12),
          if (todaysWorkouts.isEmpty)
            EmptyStateCard(
              icon: FontAwesomeIcons.dumbbell,
              title: 'Tidak ada latihan terjadwal hari ini',
              subtitle: 'Ketuk + untuk menambah latihan ke rencana Anda.',
              action: FilledButton.icon(
                onPressed: () => _openAdd(context),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.greenDeep,
                ),
                icon: const FaIcon(FontAwesomeIcons.plus),
                label: const Text('Tambah Latihan'),
              ),
            )
          else
            ...todaysWorkouts.map((w) {
              final exercise = repo.exerciseFor(w);
              if (exercise == null) return const SizedBox.shrink();
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: WorkoutListItem(
                  workout: w,
                  exercise: exercise,
                  log: repo.logFor(w.id, today),
                  onTap: () => _openDetail(context, w, today),
                  onComplete: () => _complete(context, w, today),
                  onEdit: () => _openEdit(context, w),
                  onDelete: () => _delete(context, w),
                  onConfirmDelete: () => _confirmDelete(context, w),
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
    repo.recordLog(w, day, w.totalTarget, completed: true);
    AppNotification.show(
      context,
      '${exercise?.name ?? "Latihan"} selesai',
      type: AppNotificationType.success,
    );
  }

  void _delete(BuildContext context, Workout w) {
    final repo = AppScope.of(context);
    final exercise = repo.exerciseFor(w);
    SoundService.instance.delete();
    repo.deleteWorkout(w.id);
    AppNotification.show(
      context,
      '${exercise?.name ?? "Latihan"} dihapus',
      type: AppNotificationType.warning,
    );
  }

  /// Asks for confirmation before a workout is permanently removed.
  Future<bool> _confirmDelete(BuildContext context, Workout w) async {
    final repo = AppScope.of(context);
    final exercise = repo.exerciseFor(w);
    return showConfirmDialog(
      context,
      title: 'Hapus latihan?',
      message:
          '"${exercise?.name ?? "Latihan"}" akan dihapus dari rencana Anda.',
      destructive: true,
    );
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

  void _openEdit(BuildContext context, Workout w) {
    SoundService.instance.tap();
    Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => AddWorkoutScreen(workout: w)));
  }

  void _openShare(BuildContext context, DateTime day) {
    SoundService.instance.tap();
    final repo = AppScope.of(context);
    ShareSheet.show(context, repo.todaySummary(day));
  }
}
