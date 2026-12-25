import '../models/exercise.dart';

/// Predefined exercise library shipped with MyWorkout.
class ExerciseLibrary {
  ExerciseLibrary._();

  /// Body-weight / cardio exercises (no equipment), shown under "Body Weight".
  static const List<Exercise> bodyweight = [
    Exercise(
      id: 'push_up',
      name: 'Push Up',
      metric: WorkoutMetric.reps,
      defaultTarget: 10,
      defaultSets: 3,
      asset: 'push_up',
      hasMovement: true,
    ),
    Exercise(
      id: 'pull_up',
      name: 'Pull Up',
      metric: WorkoutMetric.reps,
      defaultTarget: 5,
      defaultSets: 3,
      asset: 'pull_up',
      hasMovement: true,
    ),
    Exercise(
      id: 'squat',
      name: 'Squat',
      metric: WorkoutMetric.reps,
      defaultTarget: 10,
      defaultSets: 3,
      asset: 'squat',
      hasMovement: true,
    ),
    Exercise(
      id: 'sit_up',
      name: 'Sit Up',
      metric: WorkoutMetric.reps,
      defaultTarget: 10,
      defaultSets: 3,
      asset: 'sit_up',
      hasMovement: true,
    ),
    Exercise(
      id: 'plank',
      name: 'Plank',
      metric: WorkoutMetric.seconds,
      defaultTarget: 90,
      asset: 'plank',
      hasMovement: false,
    ),
    Exercise(
      id: 'running',
      name: 'Lari',
      metric: WorkoutMetric.kilometers,
      defaultTarget: 5,
      asset: 'running',
      hasMovement: true,
    ),
    Exercise(
      id: 'cycling',
      name: 'Bersepeda',
      metric: WorkoutMetric.kilometers,
      defaultTarget: 8,
      asset: 'cycling',
      hasMovement: true,
    ),
    Exercise(
      id: 'brisk_walking',
      name: 'Jalan Cepat',
      metric: WorkoutMetric.kilometers,
      defaultTarget: 3,
      asset: 'brisk_walking',
      hasMovement: true,
    ),
    Exercise(
      id: 'lunges',
      name: 'Lunges',
      metric: WorkoutMetric.reps,
      defaultTarget: 10,
      defaultSets: 3,
      asset: 'lunges',
      hasMovement: true,
    ),
    Exercise(
      id: 'deadhang',
      name: 'Dead Hang',
      metric: WorkoutMetric.seconds,
      defaultTarget: 30,
      asset: 'deadhang',
      hasMovement: false,
    ),
    Exercise(
      id: 'bulgarian_squat',
      name: 'Bulgarian Split Squat',
      metric: WorkoutMetric.reps,
      defaultTarget: 10,
      defaultSets: 3,
      asset: 'bulgarian_squat',
      hasMovement: true,
    ),
    Exercise(
      id: 'dips',
      name: 'Dips',
      metric: WorkoutMetric.reps,
      defaultTarget: 8,
      defaultSets: 3,
      asset: 'dips',
      hasMovement: true,
    ),
  ];

  /// Weight-training exercises (Saitama sprite icons), shown under "Gym".
  ///
  /// Each `asset` references a raster `.png` icon (with a matching `_2.png`
  /// pose for the movement animation) instead of the vector `.svg` used by the
  /// body-weight exercises.
  static const List<Exercise> gym = [
    Exercise(
      id: 'lateral_raise',
      name: 'Lateral Raise',
      metric: WorkoutMetric.reps,
      defaultTarget: 12,
      defaultSets: 3,
      asset: 'lateral_raise.png',
      hasMovement: true,
    ),
    Exercise(
      id: 'shoulder_press',
      name: 'Shoulder Press',
      metric: WorkoutMetric.reps,
      defaultTarget: 10,
      defaultSets: 3,
      asset: 'shoulder_press.png',
      hasMovement: true,
    ),
    Exercise(
      id: 'lat_pulldown',
      name: 'Lat Pulldown',
      metric: WorkoutMetric.reps,
      defaultTarget: 10,
      defaultSets: 3,
      asset: 'lat_pulldown.png',
      hasMovement: true,
    ),
    Exercise(
      id: 'bicep_curl',
      name: 'Bicep Curl',
      metric: WorkoutMetric.reps,
      defaultTarget: 12,
      defaultSets: 3,
      asset: 'bicep_curl.png',
      hasMovement: true,
    ),
    Exercise(
      id: 'overhead_press',
      name: 'Overhead Press',
      metric: WorkoutMetric.reps,
      defaultTarget: 8,
      defaultSets: 3,
      asset: 'overhead_press.png',
      hasMovement: true,
    ),
    Exercise(
      id: 'bent_over_row',
      name: 'Bent Over Row',
      metric: WorkoutMetric.reps,
      defaultTarget: 10,
      defaultSets: 3,
      asset: 'bent_over_row.png',
      hasMovement: true,
    ),
    Exercise(
      id: 'deadlift',
      name: 'Deadlift',
      metric: WorkoutMetric.reps,
      defaultTarget: 6,
      defaultSets: 3,
      asset: 'deadlift.png',
      hasMovement: true,
    ),
    Exercise(
      id: 'barbell_squat',
      name: 'Barbell Squat',
      metric: WorkoutMetric.reps,
      defaultTarget: 8,
      defaultSets: 3,
      asset: 'barbell_squat.png',
      hasMovement: true,
    ),
    Exercise(
      id: 'single_arm_dumbbell_row',
      name: 'Single Arm Dumbbell Row',
      metric: WorkoutMetric.reps,
      defaultTarget: 12,
      defaultSets: 3,
      asset: 'single_arm_dumbbell_row.png',
      hasMovement: false,
    ),
    Exercise(
      id: 'bent_over_dumbbell_row',
      name: 'Bent Over Dumbbell Row',
      metric: WorkoutMetric.reps,
      defaultTarget: 12,
      defaultSets: 3,
      asset: 'bent_over_dumbbell_row.png',
      hasMovement: false,
    ),
    Exercise(
      id: 'seated_cable_row',
      name: 'Seated Cable Row',
      metric: WorkoutMetric.reps,
      defaultTarget: 12,
      defaultSets: 3,
      asset: 'seated_cable_row.png',
      hasMovement: false,
    ),
    Exercise(
      id: 'seated_dumbbell_shoulder_press',
      name: 'Seated Dumbbell Shoulder Press',
      metric: WorkoutMetric.reps,
      defaultTarget: 12,
      defaultSets: 3,
      asset: 'seated_dumbbell_shoulder_press.png',
      hasMovement: false,
    ),
    Exercise(
      id: 'dumbbell_lateral_raise',
      name: 'Dumbbell Lateral Raise',
      metric: WorkoutMetric.reps,
      defaultTarget: 12,
      defaultSets: 3,
      asset: 'dumbbell_lateral_raise.png',
      hasMovement: false,
    ),
    Exercise(
      id: 'bent_over_dumbbell_reverse_fly',
      name: 'Bent Over Dumbbell Reverse Fly',
      metric: WorkoutMetric.reps,
      defaultTarget: 12,
      defaultSets: 3,
      asset: 'bent_over_dumbbell_reverse_fly.png',
      hasMovement: false,
    ),
    Exercise(
      id: 'dumbbell_front_raise',
      name: 'Dumbbell Front Raise',
      metric: WorkoutMetric.reps,
      defaultTarget: 12,
      defaultSets: 3,
      asset: 'dumbbell_front_raise.png',
      hasMovement: false,
    ),
  ];

  /// Recovery / self-care activities shown under "Recovery".
  static const List<Exercise> recovery = [
    Exercise(
      id: 'whey_protein',
      name: 'Minum Whey Protein',
      metric: WorkoutMetric.reps,
      defaultTarget: 1,
      defaultSets: 1,
      asset: 'whey_protein',
      hasMovement: false,
    ),
    Exercise(
      id: 'sleep',
      name: 'Tidur',
      metric: WorkoutMetric.seconds,
      defaultTarget: 28800,
      asset: 'sleep',
      hasMovement: false,
    ),
    Exercise(
      id: 'meal_reminder',
      name: 'Pengingat Makan',
      metric: WorkoutMetric.reps,
      defaultTarget: 3,
      defaultSets: 1,
      asset: 'meal_reminder',
      hasMovement: false,
    ),
    Exercise(
      id: 'stretching',
      name: 'Stretching',
      metric: WorkoutMetric.seconds,
      defaultTarget: 600,
      asset: 'stretching',
      hasMovement: false,
    ),
  ];

  /// Every predefined exercise (body-weight + gym + recovery), used for lookups
  /// and the combined library.
  static List<Exercise> get predefined => [...bodyweight, ...gym, ...recovery];

  /// Whether [id] belongs to the gym (weight-training) category.
  static bool isGym(String id) => gym.any((e) => e.id == id);

  /// Whether [id] belongs to the recovery category.
  static bool isRecovery(String id) => recovery.any((e) => e.id == id);

  static Exercise byId(String id) {
    for (final e in predefined) {
      if (e.id == id) return e;
    }
    return bodyweight.first;
  }
}
