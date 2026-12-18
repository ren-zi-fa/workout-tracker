import 'dart:math';

import '../models/activity_log.dart';
import '../models/exercise.dart';
import '../models/workout.dart';
import '../utils/formatters.dart';
import 'exercise_library.dart';

/// Sample/dummy data used for development and staging environments only.
///
/// Kept entirely separate from the main application and from user data. It is
/// only ever inserted by [DatabaseSeeder] (never by widgets or screens) and is
/// always tagged with `isDummy = true` so it can be distinguished from, and
/// filtered out ahead of, real user data.
class DummyData {
  DummyData._();

  static final DateTime _now = DateTime.now();

  static const String profileName = 'Alex';
  static const double profileWeight = 72.5;
  static const double profileHeight = 175;
  static const double profileWaist = 82;

  /// A handful of workouts scheduled for today and the next few days.
  static List<Workout> buildWorkouts() {
    final createdAt = _now.subtract(const Duration(days: 1));
    final today = normalizeDay(_now);

    Workout workout(
      String id,
      String exerciseId,
      WorkoutMetric metric,
      double target,
      int daysFromToday, {
      int? sets,
    }) {
      return Workout(
        id: id,
        exerciseId: exerciseId,
        metric: metric,
        target: target,
        sets: sets,
        date: today.add(Duration(days: daysFromToday)),
        createdAt: createdAt,
        isDummy: true,
      );
    }

    return [
      // Today
      workout('dummy_push_up', 'push_up', WorkoutMetric.reps, 10, 0, sets: 3),
      workout('dummy_plank', 'plank', WorkoutMetric.seconds, 90, 0),
      // Tomorrow
      workout('dummy_squat', 'squat', WorkoutMetric.reps, 10, 1, sets: 3),
      workout('dummy_running', 'running', WorkoutMetric.kilometers, 5, 1),
      // +2 days
      workout('dummy_pull_up', 'pull_up', WorkoutMetric.reps, 5, 2, sets: 3),
      // +3 days
      workout('dummy_cycling', 'cycling', WorkoutMetric.kilometers, 8, 3),
      workout('dummy_jump_rope', 'jump_rope', WorkoutMetric.reps, 30, 3, sets: 3),
    ];
  }

  /// Generates ~5 months of deterministic history so the heatmap and stats
  /// look alive, plus in-progress entries for today's scheduled workouts.
  static List<ActivityLog> buildLogs(List<Workout> workouts) {
    final random = Random(7);
    final logs = <ActivityLog>[];
    const totalDays = 150;

    // Synthetic completed history across the past months.
    final pool = ExerciseLibrary.predefined;
    for (var offset = totalDays; offset >= 1; offset--) {
      final day = normalizeDay(_now.subtract(Duration(days: offset)));
      final count = 1 + random.nextInt(3);
      for (var i = 0; i < count; i++) {
        final e = pool[random.nextInt(pool.length)];
        logs.add(
          _historyLog('hist_${day.millisecondsSinceEpoch}_$i', e, day, random),
        );
      }
    }

    // In-progress entries for today's scheduled workouts.
    final today = normalizeDay(_now);
    for (final w in workouts) {
      if (!w.onDay(today)) continue;
      logs.add(ActivityLog(
        id: 'dummy_log_today_${w.id}',
        workoutId: w.id,
        exerciseId: w.exerciseId,
        name: _nameFor(w.exerciseId),
        metric: w.metric,
        target: w.target,
        sets: w.sets,
        value: _round(w.metric, w.totalTarget * 0.5),
        completed: false,
        date: today,
        isDummy: true,
      ));
    }

    return logs;
  }

  static String _nameFor(String exerciseId) =>
      ExerciseLibrary.byId(exerciseId).name;

  static ActivityLog _historyLog(
    String id,
    Exercise e,
    DateTime day,
    Random random,
  ) {
    final totalTarget = e.metric == WorkoutMetric.reps && e.defaultSets != null
        ? e.defaultSets! * e.defaultTarget
        : e.defaultTarget;
    final completed = random.nextDouble() > 0.25;
    final value = completed
        ? totalTarget
        : _round(e.metric, totalTarget * (0.3 + random.nextDouble() * 0.6));
    return ActivityLog(
      id: id,
      workoutId: '',
      exerciseId: e.id,
      name: e.name,
      metric: e.metric,
      target: e.defaultTarget,
      sets: e.defaultSets,
      value: value,
      completed: completed,
      date: day,
      isDummy: true,
    );
  }

  static double _round(WorkoutMetric metric, double v) {
    switch (metric) {
      case WorkoutMetric.reps:
      case WorkoutMetric.seconds:
        return v.roundToDouble();
      case WorkoutMetric.kilometers:
        return double.parse(v.toStringAsFixed(1));
    }
  }
}
