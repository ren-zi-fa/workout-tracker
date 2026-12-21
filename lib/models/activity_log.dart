import 'exercise.dart';

/// A single tracked activity entry for a workout on a given day.
///
/// Self-contained: it snapshots the exercise name, metric and target so that
/// history remains intact even if the workout/exercise is later edited or
/// deleted.
class ActivityLog {
  final String id;
  final String workoutId;
  final String exerciseId;

  /// Snapshot of the exercise name at the time of logging.
  final String name;
  final WorkoutMetric metric;

  /// Snapshot of the target at the time of logging.
  final double target;

  /// Snapshot of the number of sets at the time of logging (reps exercises).
  final int? sets;

  /// Value completed (reps / seconds / km).
  final double value;

  /// Whether the user explicitly marked the workout complete.
  final bool completed;

  /// Whether this entry was seeded as dummy data (development/staging only).
  final bool isDummy;

  /// The local day this entry belongs to (normalized to midnight).
  final DateTime date;

  const ActivityLog({
    required this.id,
    required this.workoutId,
    required this.exerciseId,
    required this.name,
    required this.metric,
    required this.target,
    required this.value,
    required this.completed,
    required this.date,
    this.sets,
    this.isDummy = false,
  });

  /// The total target amount (sets × reps per set for reps exercises).
  double get totalTarget =>
      metric == WorkoutMetric.reps && sets != null && sets! > 1
      ? sets! * target
      : target;

  /// Progress as a 0..1 fraction, measured against the total target so each
  /// completed set contributes an equal share of the overall progress.
  double get progress =>
      totalTarget <= 0 ? 0 : (value / totalTarget).clamp(0.0, 1.0).toDouble();

  Map<String, dynamic> toJson() => {
    'id': id,
    'workoutId': workoutId,
    'exerciseId': exerciseId,
    'name': name,
    'metric': metric.key,
    'target': target,
    'sets': sets,
    'value': value,
    'completed': completed,
    'isDummy': isDummy,
    'date': date.toIso8601String(),
  };

  factory ActivityLog.fromJson(Map<String, dynamic> json) => ActivityLog(
    id: json['id'] as String,
    workoutId: json['workoutId'] as String? ?? '',
    exerciseId: json['exerciseId'] as String? ?? '',
    name: json['name'] as String? ?? 'Latihan',
    metric: WorkoutMetric.fromKey(json['metric'] as String?),
    target: (json['target'] as num?)?.toDouble() ?? 0,
    sets: json['sets'] as int?,
    value: (json['value'] as num?)?.toDouble() ?? 0,
    completed: json['completed'] as bool? ?? false,
    isDummy: json['isDummy'] as bool? ?? false,
    date: DateTime.tryParse(json['date'] as String? ?? '') ?? DateTime.now(),
  );
}
