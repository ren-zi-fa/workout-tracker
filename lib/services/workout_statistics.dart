import '../models/activity_log.dart';
import '../models/exercise.dart';
import '../models/today_summary.dart';
import '../models/workout.dart';
import '../utils/formatters.dart';

/// Pure, side-effect-free computations over workout data.
///
/// Kept separate from [WorkoutRepository] so statistics stay easy to reason
/// about and test independently of persistence and change notification.
class WorkoutStatistics {
  WorkoutStatistics._();

  /// Builds the summary of workouts scheduled for [day] (used by the share
  /// feature to render the share card).
  static TodaySummary todaySummary({
    required List<Workout> workouts,
    required List<ActivityLog> logs,
    required List<Exercise> exercises,
    required String profileName,
    required DateTime day,
  }) {
    final items = <TodayWorkoutItem>[];
    for (final w in workouts) {
      if (!w.onDay(day)) continue;
      final exercise = _exerciseById(exercises, w.exerciseId);
      if (exercise == null) continue;
      final log = _logFor(logs, w.id, day);
      final value = log?.value ?? 0;
      items.add(
        TodayWorkoutItem(
          name: exercise.name,
          asset: exercise.asset,
          targetLabel: w.targetLabel,
          valueLabel: w.metric.format(value),
          completed: log?.completed ?? false,
        ),
      );
    }
    return TodaySummary(
      date: normalizeDay(day),
      profileName: profileName,
      streak: currentStreak(logs, DateTime.now()),
      items: items,
    );
  }

  /// Number of completed activities per day (for the contribution heatmap).
  static Map<DateTime, int> heatmapData(List<ActivityLog> logs) {
    final map = <DateTime, int>{};
    for (final l in logs) {
      if (!l.completed) continue;
      final key = normalizeDay(l.date);
      map[key] = (map[key] ?? 0) + 1;
    }
    return map;
  }

  /// Total distance (km) across all logged kilometer-based activities.
  static double totalDistanceKm(List<ActivityLog> logs) {
    var sum = 0.0;
    for (final l in logs) {
      if (l.metric == WorkoutMetric.kilometers) sum += l.value;
    }
    return double.parse(sum.toStringAsFixed(1));
  }

  static int completedCount(List<ActivityLog> logs) =>
      logs.where((l) => l.completed).length;

  /// Current streak of consecutive days with at least one completed activity.
  static int currentStreak(List<ActivityLog> logs, DateTime now) {
    final done = <String>{};
    for (final l in logs) {
      if (l.completed) done.add(dayKey(l.date));
    }
    var day = normalizeDay(now);
    if (!done.contains(dayKey(day))) {
      day = day.subtract(const Duration(days: 1));
      if (!done.contains(dayKey(day))) return 0;
    }
    var streak = 0;
    while (done.contains(dayKey(day))) {
      streak++;
      day = day.subtract(const Duration(days: 1));
    }
    return streak;
  }

  static Exercise? _exerciseById(List<Exercise> exercises, String id) {
    for (final e in exercises) {
      if (e.id == id) return e;
    }
    return null;
  }

  static ActivityLog? _logFor(
    List<ActivityLog> logs,
    String workoutId,
    DateTime day,
  ) {
    final key = normalizeDay(day);
    for (final l in logs) {
      if (l.workoutId == workoutId && sameDay(l.date, key)) return l;
    }
    return null;
  }
}
