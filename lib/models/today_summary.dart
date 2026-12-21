/// Immutable snapshot of a single workout's progress for a given day,
/// rendered on the share card.
class TodayWorkoutItem {
  final String name;

  /// Base SVG asset name (no extension), e.g. "push_up".
  final String asset;

  /// Human-readable target, e.g. "3 × 10 rep", "90 dtk".
  final String targetLabel;

  /// Human-readable completed value, e.g. "2/3 set", "1 mnt 30 dtk".
  final String valueLabel;

  final bool completed;

  const TodayWorkoutItem({
    required this.name,
    required this.asset,
    required this.targetLabel,
    required this.valueLabel,
    required this.completed,
  });
}

/// A summary of today's workouts used by the share feature.
class TodaySummary {
  final DateTime date;
  final String profileName;
  final int streak;
  final List<TodayWorkoutItem> items;

  const TodaySummary({
    required this.date,
    required this.profileName,
    required this.streak,
    required this.items,
  });

  int get totalCount => items.length;
  int get completedCount => items.where((i) => i.completed).length;
  bool get isEmpty => items.isEmpty;
  bool get hasCompleted => completedCount > 0;
}
