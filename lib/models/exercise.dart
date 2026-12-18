/// The unit in which an exercise is measured and tracked.
enum WorkoutMetric {
  reps,
  seconds,
  kilometers;

  /// Short unit label, e.g. "rep", "dtk", "km".
  String get unitLabel => switch (this) {
        WorkoutMetric.reps => 'rep',
        WorkoutMetric.seconds => 'dtk',
        WorkoutMetric.kilometers => 'km',
      };

  /// Human-readable category name.
  String get displayName => switch (this) {
        WorkoutMetric.reps => 'Repetisi',
        WorkoutMetric.seconds => 'Durasi',
        WorkoutMetric.kilometers => 'Jarak',
      };

  /// Increment used by the +/- stepper.
  double get step => switch (this) {
        WorkoutMetric.reps => 1,
        WorkoutMetric.seconds => 15,
        WorkoutMetric.kilometers => 0.5,
      };

  /// Larger increment used by a long press.
  double get bigStep => switch (this) {
        WorkoutMetric.reps => 5,
        WorkoutMetric.seconds => 60,
        WorkoutMetric.kilometers => 1,
      };

  /// Format a value with its unit, e.g. "30 rep", "1 mnt 30 dtk", "5.0 km".
  String format(double value) => switch (this) {
        WorkoutMetric.reps => '${value.round()} rep',
        WorkoutMetric.seconds => _formatSeconds(value),
        WorkoutMetric.kilometers => '${value.toStringAsFixed(1)} km',
      };

  /// Format the raw number without a unit (used inside text fields).
  String formatValue(double value) => switch (this) {
        WorkoutMetric.reps => '${value.round()}',
        WorkoutMetric.seconds => '${value.round()}',
        WorkoutMetric.kilometers => value.toStringAsFixed(1),
      };

  static String _formatSeconds(double value) {
    final total = value.round();
    if (total < 60) return '$total dtk';
    final minutes = total ~/ 60;
    final seconds = total % 60;
    if (seconds == 0) return '$minutes mnt';
    return '$minutes mnt $seconds dtk';
  }

  /// Serialization key.
  String get key => name;

  static WorkoutMetric fromKey(String? key) {
    for (final m in WorkoutMetric.values) {
      if (m.name == key) return m;
    }
    return WorkoutMetric.reps;
  }
}

/// A single exercise definition (predefined library entry or a custom one).
class Exercise {
  final String id;
  final String name;
  final WorkoutMetric metric;
  final double defaultTarget;

  /// Default number of sets for reps-based exercises (null for time/distance).
  final int? defaultSets;

  /// Base asset name (without extension), e.g. "push_up".
  final String asset;

  /// Whether this exercise has sequential movement poses for animation.
  final bool hasMovement;

  final bool isCustom;

  const Exercise({
    required this.id,
    required this.name,
    required this.metric,
    required this.defaultTarget,
    required this.asset,
    this.defaultSets,
    this.hasMovement = false,
    this.isCustom = false,
  });

  Exercise copyWith({
    String? name,
    WorkoutMetric? metric,
    double? defaultTarget,
    int? defaultSets,
    bool clearDefaultSets = false,
    String? asset,
    bool? hasMovement,
    bool? isCustom,
  }) {
    return Exercise(
      id: id,
      name: name ?? this.name,
      metric: metric ?? this.metric,
      defaultTarget: defaultTarget ?? this.defaultTarget,
      defaultSets: clearDefaultSets
          ? null
          : (defaultSets ?? this.defaultSets),
      asset: asset ?? this.asset,
      hasMovement: hasMovement ?? this.hasMovement,
      isCustom: isCustom ?? this.isCustom,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'metric': metric.key,
        'defaultTarget': defaultTarget,
        'defaultSets': defaultSets,
        'asset': asset,
        'hasMovement': hasMovement,
        'isCustom': isCustom,
      };

  factory Exercise.fromJson(Map<String, dynamic> json) => Exercise(
        id: json['id'] as String,
        name: json['name'] as String,
        metric: WorkoutMetric.fromKey(json['metric'] as String?),
        defaultTarget: (json['defaultTarget'] as num?)?.toDouble() ?? 0,
        defaultSets: json['defaultSets'] as int?,
        asset: json['asset'] as String? ?? 'custom',
        hasMovement: json['hasMovement'] as bool? ?? false,
        isCustom: json['isCustom'] as bool? ?? true,
      );
}
