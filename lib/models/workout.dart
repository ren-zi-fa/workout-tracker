import 'exercise.dart';

/// A single scheduled workout: an exercise plus a personal target scheduled
/// for one specific day (no recurring schedule).
class Workout {
  final String id;
  final String exerciseId;
  final WorkoutMetric metric;
  final double target;

  /// Number of sets (for reps-based exercises). For reps exercises [target]
  /// is the number of reps per set. Null for time/distance exercises.
  final int? sets;

  /// The day this workout is scheduled for (normalized to midnight).
  final DateTime date;

  /// Reminder time in minutes since midnight (0..1439), or null when no
  /// alarm is set.
  final int? reminderMinutes;

  /// Whether this workout was seeded as dummy data (development/staging only).
  final bool isDummy;

  final DateTime createdAt;

  const Workout({
    required this.id,
    required this.exerciseId,
    required this.metric,
    required this.target,
    required this.date,
    required this.createdAt,
    this.sets,
    this.reminderMinutes,
    this.isDummy = false,
  });

  /// Whether this workout is scheduled on [day] (same local day).
  bool onDay(DateTime day) =>
      day.year == date.year && day.month == date.month && day.day == date.day;

  /// The total target amount (sets × reps per set for reps exercises).
  double get totalTarget =>
      metric == WorkoutMetric.reps && sets != null && sets! > 1
      ? sets! * target
      : target;

  /// Whether progress is tracked per set (reps exercises) rather than by
  /// individual reps/seconds/km.
  bool get tracksSets => metric == WorkoutMetric.reps;

  /// Total number of sets for reps exercises (always at least 1).
  int get totalSets {
    if (metric != WorkoutMetric.reps) return 1;
    final s = sets ?? 1;
    return s < 1 ? 1 : s;
  }

  /// Number of sets completed, derived from a stored reps value.
  int setsDone(double value) {
    if (!tracksSets || target <= 0) return value.round();
    final done = (value / target).round();
    final max = totalSets;
    return done < 0 ? 0 : (done > max ? max : done);
  }

  /// Human-readable completion, e.g. "2/3 set" for reps, "90 dtk" otherwise.
  String doneLabel(double value) =>
      tracksSets ? '${setsDone(value)}/$totalSets set' : metric.format(value);

  /// A neutral placeholder exercise used only when the referenced exercise is
  /// somehow missing, so tracking and logging never misattribute the workout.
  Exercise get fallbackExercise => Exercise(
    id: exerciseId,
    name: 'Latihan',
    metric: metric,
    defaultTarget: target,
    asset: 'custom',
  );

  /// Human-readable target, e.g. "3 × 10 rep", "90 dtk", "5.0 km".
  String get targetLabel {
    if (metric == WorkoutMetric.reps && sets != null && sets! > 1) {
      return '$sets × ${target.round()} rep';
    }
    return metric.format(target);
  }

  Workout copyWith({
    String? exerciseId,
    WorkoutMetric? metric,
    double? target,
    int? sets,
    bool clearSets = false,
    DateTime? date,
    int? reminderMinutes,
    bool clearReminder = false,
    bool? isDummy,
  }) {
    return Workout(
      id: id,
      exerciseId: exerciseId ?? this.exerciseId,
      metric: metric ?? this.metric,
      target: target ?? this.target,
      sets: clearSets ? null : (sets ?? this.sets),
      date: date ?? this.date,
      reminderMinutes: clearReminder
          ? null
          : (reminderMinutes ?? this.reminderMinutes),
      isDummy: isDummy ?? this.isDummy,
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'exerciseId': exerciseId,
    'metric': metric.key,
    'target': target,
    'sets': sets,
    'date': date.toIso8601String(),
    'reminderMinutes': reminderMinutes,
    'isDummy': isDummy,
    'createdAt': createdAt.toIso8601String(),
  };

  factory Workout.fromJson(Map<String, dynamic> json) => Workout(
    id: json['id'] as String,
    exerciseId: json['exerciseId'] as String,
    metric: WorkoutMetric.fromKey(json['metric'] as String?),
    target: (json['target'] as num?)?.toDouble() ?? 0,
    sets: json['sets'] as int?,
    date:
        DateTime.tryParse(json['date'] as String? ?? '') ??
        DateTime.now().add(const Duration(days: 1)),
    reminderMinutes: json['reminderMinutes'] as int?,
    isDummy: json['isDummy'] as bool? ?? false,
    createdAt:
        DateTime.tryParse(json['createdAt'] as String? ?? '') ?? DateTime.now(),
  );
}
