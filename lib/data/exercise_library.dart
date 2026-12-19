import '../models/exercise.dart';

/// Predefined exercise library shipped with MyWorkout.
class ExerciseLibrary {
  ExerciseLibrary._();

  static const List<Exercise> predefined = [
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

  static Exercise byId(String id) =>
      predefined.firstWhere((e) => e.id == id, orElse: () => predefined.first);
}
