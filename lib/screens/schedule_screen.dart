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
import '../widgets/day_chip.dart';
import '../widgets/empty_state_card.dart';
import '../widgets/section_header.dart';
import '../widgets/workout_list_item.dart';
import 'add_workout_screen.dart';
import 'workout_detail_screen.dart';

class ScheduleScreen extends StatefulWidget {
  const ScheduleScreen({super.key});

  @override
  State<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends State<ScheduleScreen> {
  late DateTime _selected;

  @override
  void initState() {
    super.initState();
    _selected = normalizeDay(DateTime.now());
  }

  DateTime get _monday =>
      _selected.subtract(Duration(days: _selected.weekday - 1));

  @override
  Widget build(BuildContext context) {
    final repo = AppScope.of(context);
    final today = normalizeDay(DateTime.now());
    final monday = _monday;
    final weekDays = List.generate(7, (i) => monday.add(Duration(days: i)));
    final workouts = repo.workoutsForDay(_selected);

    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            child: Text(
              'Jadwal',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          const SizedBox(height: 16),
          showcaseTarget(
            FeatureTourKeys.scheduleDayStrip,
            SizedBox(
              height: 74,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                scrollDirection: Axis.horizontal,
                itemCount: 7,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, i) {
                  final day = weekDays[i];
                  return DayChip(
                    day: day,
                    selected: sameDay(day, _selected),
                    isToday: sameDay(day, today),
                    count: repo.workoutsForDay(day).length,
                    onTap: () {
                      SoundService.instance.schedule();
                      setState(() => _selected = day);
                    },
                  );
                },
              ),
            ),
          ),
          const SizedBox(height: 20),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: SectionHeader(
              title: weekdayName(_selected),
              subtitle: '${workouts.length} latihan',
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: workouts.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                      child: SizedBox(
                        width: double.infinity,
                        child: EmptyStateCard(
                          icon: FontAwesomeIcons.calendarCheck,
                          title: 'Tidak ada latihan pada hari ini',
                          subtitle: 'Ketuk + untuk menjadwalkan sesuatu.',
                        ),
                      ),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 96),
                    itemCount: workouts.length,
                    itemBuilder: (context, i) {
                      final w = workouts[i];
                      final exercise = repo.exerciseFor(w);
                      if (exercise == null) return const SizedBox.shrink();
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: WorkoutListItem(
                          workout: w,
                          exercise: exercise,
                          log: repo.logFor(w.id, _selected),
                          onTap: () => _openDetail(context, w),
                          onComplete: () => _complete(context, w),
                          onEdit: () => _openEdit(context, w),
                          onDelete: () => _delete(context, w),
                          onConfirmDelete: () => _confirmDelete(context, w),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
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

  void _complete(BuildContext context, Workout w) {
    final repo = AppScope.of(context);
    SoundService.instance.select();
    repo.recordLog(w, _selected, w.totalTarget, completed: true);
  }

  void _openDetail(BuildContext context, Workout w) {
    SoundService.instance.tap();
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => WorkoutDetailScreen(workout: w, day: _selected),
      ),
    );
  }

  void _openEdit(BuildContext context, Workout w) {
    SoundService.instance.tap();
    Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => AddWorkoutScreen(workout: w)));
  }
}
