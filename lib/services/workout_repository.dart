import 'package:flutter/foundation.dart';

import '../config/app_config.dart';
import '../data/database_seeder.dart';
import '../data/exercise_library.dart';
import '../models/activity_log.dart';
import '../models/exercise.dart';
import '../models/today_summary.dart';
import '../models/workout.dart';
import '../utils/formatters.dart';
import 'reminder_scheduler.dart';
import 'storage_service.dart';
import 'workout_statistics.dart';

/// Single source of truth for all workout data.
///
/// A [ChangeNotifier] that persists to local storage and is consumed through
/// [AppScope] (an InheritedNotifier) so widgets rebuild on change.
class WorkoutRepository extends ChangeNotifier {
  final StorageService storage = StorageService.instance;

  final List<Exercise> _customExercises = [];
  final List<Workout> _workouts = [];
  final List<ActivityLog> _logs = [];

  String get profileName => storage.profileName ?? 'Alex';
  bool get onboardingDone => storage.onboardingDone;
  bool get featureTourDone => storage.featureTourDone;

  double? get profileWeight => storage.profileWeight;
  double? get profileHeight => storage.profileHeight;
  double? get profileWaist => storage.profileWaist;
  DateTime? get profileCreatedAt => storage.profileCreatedAt;

  /// Estimated size (bytes) of the app's locally persisted data.
  int get storageUsageBytes => storage.dataSizeBytes;

  List<Exercise> get customExercises => List.unmodifiable(_customExercises);
  List<Exercise> get allExercises => [
    ...ExerciseLibrary.predefined,
    ..._customExercises,
  ];
  List<Workout> get workouts => List.unmodifiable(_workouts);
  List<ActivityLog> get logs => List.unmodifiable(_logs);

  static int _seq = 0;

  static String _newId(String prefix) =>
      '$prefix${DateTime.now().microsecondsSinceEpoch}_${_seq++}';

  // ---------------------------------------------------------------------------
  // Load / persist
  // ---------------------------------------------------------------------------

  Future<void> load() async {
    await storage.init();

    // Seed dummy data (no-op in production or when already seeded).
    await DatabaseSeeder(storage).seedIfNeeded();

    _reload();
    await _backfillProfileCreatedAt();
    notifyListeners();
  }

  /// (Re)loads the in-memory lists from storage.
  ///
  /// In production any dummy rows are filtered out so the app always starts
  /// without dummy data, while user data is preserved untouched.
  void _reload() {
    _customExercises
      ..clear()
      ..addAll(
        _dedupeById(
          storage.readJsonList(storage.exercisesKey).map(Exercise.fromJson),
          (e) => e.id,
        ),
      );

    var workouts = _dedupeById(
      storage.readJsonList(storage.workoutsKey).map(Workout.fromJson),
      (w) => w.id,
    ).toList();
    var logs = _dedupeLogs(
      storage.readJsonList(storage.logsKey).map(ActivityLog.fromJson),
    );

    if (AppConfig.instance.isProduction) {
      workouts = workouts.where((w) => !w.isDummy).toList();
      logs = logs.where((l) => !l.isDummy).toList();
    }

    _workouts
      ..clear()
      ..addAll(workouts);
    _logs
      ..clear()
      ..addAll(logs);
  }

  /// Keeps the first occurrence of each [id] (insertion order preserved).
  static List<T> _dedupeById<T>(Iterable<T> items, String Function(T) id) {
    final seen = <String>{};
    final result = <T>[];
    for (final item in items) {
      if (seen.add(id(item))) result.add(item);
    }
    return result;
  }

  /// Removes duplicate logs (same id, or same workout+day), keeping the most
  /// recently written one, so corrupted/merged backups can't double-count.
  static List<ActivityLog> _dedupeLogs(Iterable<ActivityLog> logs) {
    final byId = <String, ActivityLog>{};
    for (final l in logs) {
      byId[l.id] = l;
    }
    final byDay = <String, ActivityLog>{};
    for (final l in byId.values) {
      byDay['${l.workoutId}\u0000${dayKey(l.date)}'] = l;
    }
    return byDay.values.toList();
  }

  Future<void> _saveExercises() async {
    await storage.writeJsonList(
      storage.exercisesKey,
      _customExercises.map((e) => e.toJson()).toList(),
    );
  }

  Future<void> _saveWorkouts() async {
    await storage.writeJsonList(
      storage.workoutsKey,
      _workouts.map((w) => w.toJson()).toList(),
    );
  }

  Future<void> _saveLogs() async {
    await storage.writeJsonList(
      storage.logsKey,
      _logs.map((l) => l.toJson()).toList(),
    );
  }

  /// Persists every list (used by operations that touch more than one list).
  Future<void> _save() async {
    await _saveExercises();
    await _saveWorkouts();
    await _saveLogs();
  }

  // ---------------------------------------------------------------------------
  // Lookups
  // ---------------------------------------------------------------------------

  Exercise? exerciseById(String id) {
    for (final e in allExercises) {
      if (e.id == id) return e;
    }
    return null;
  }

  Exercise? exerciseFor(Workout workout) => exerciseById(workout.exerciseId);

  // ---------------------------------------------------------------------------
  // Exercises
  // ---------------------------------------------------------------------------

  Future<Exercise> addCustomExercise({
    required String name,
    required WorkoutMetric metric,
    required double target,
  }) async {
    final exercise = Exercise(
      id: _newId('ex_'),
      name: name.trim(),
      metric: metric,
      defaultTarget: target,
      asset: 'custom',
      hasMovement: false,
      isCustom: true,
    );
    _customExercises.add(exercise);
    await _saveExercises();
    notifyListeners();
    return exercise;
  }

  Future<void> updateCustomExercise(
    String id, {
    String? name,
    WorkoutMetric? metric,
  }) async {
    final index = _customExercises.indexWhere((e) => e.id == id);
    if (index == -1) return;
    final current = _customExercises[index];
    _customExercises[index] = current.copyWith(
      name: name ?? current.name,
      metric: metric ?? current.metric,
    );
    await _saveExercises();
    notifyListeners();
  }

  Future<void> deleteExercise(String id) async {
    _customExercises.removeWhere((e) => e.id == id);
    final removedWorkouts = _workouts.where((w) => w.exerciseId == id).toList();
    _workouts.removeWhere((w) => w.exerciseId == id);
    for (final w in removedWorkouts) {
      _logs.removeWhere((l) => l.workoutId == w.id);
      await _cancelReminders(w);
    }
    await _save();
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // Workouts
  // ---------------------------------------------------------------------------

  Future<Workout> addWorkout({
    required String exerciseId,
    required WorkoutMetric metric,
    required double target,
    int? sets,
    required DateTime date,
  }) async {
    final workout = Workout(
      id: _newId('w_'),
      exerciseId: exerciseId,
      metric: metric,
      target: target,
      sets: sets,
      date: date,
      createdAt: DateTime.now(),
    );
    _workouts.add(workout);
    await _saveWorkouts();
    notifyListeners();
    return workout;
  }

  Future<void> updateWorkout(
    Workout workout, {
    double? target,
    WorkoutMetric? metric,
    int? sets,
    bool clearSets = false,
    DateTime? date,
  }) async {
    final index = _workouts.indexWhere((w) => w.id == workout.id);
    if (index == -1) return;
    _workouts[index] = _workouts[index].copyWith(
      target: target ?? workout.target,
      metric: metric ?? workout.metric,
      sets: sets,
      clearSets: clearSets,
      date: date ?? workout.date,
    );
    await _saveWorkouts();
    await _syncReminders(_workouts[index]);
    notifyListeners();
  }

  Future<void> deleteWorkout(String id) async {
    Workout? removed;
    for (final w in _workouts) {
      if (w.id == id) {
        removed = w;
        break;
      }
    }
    _workouts.removeWhere((w) => w.id == id);
    _logs.removeWhere((l) => l.workoutId == id);
    if (removed != null) {
      await _cancelReminders(removed);
      _removeOrphanedCustomExercise(removed.exerciseId);
    }
    await _save();
    notifyListeners();
  }

  /// Removes a custom exercise that no longer has any scheduled workout, so
  /// swipe-deleting a workout can't leave orphan rows behind in storage.
  void _removeOrphanedCustomExercise(String exerciseId) {
    final index = _customExercises.indexWhere((e) => e.id == exerciseId);
    if (index == -1) return;
    if (!_customExercises[index].isCustom) return;
    if (_workouts.any((w) => w.exerciseId == exerciseId)) return;
    _customExercises.removeAt(index);
  }

  List<Workout> workoutsForDay(DateTime day) =>
      _workouts.where((w) => w.onDay(day)).toList();

  ActivityLog? logFor(String workoutId, DateTime day) {
    final key = normalizeDay(day);
    for (final l in _logs) {
      if (l.workoutId == workoutId && sameDay(l.date, key)) return l;
    }
    return null;
  }

  // ---------------------------------------------------------------------------
  // Reminders
  // ---------------------------------------------------------------------------

  /// Sets (or clears, when [reminderMinutes] is null) the daily alarm for a
  /// workout and schedules/cancels the matching local notifications.
  Future<void> setWorkoutReminder(Workout workout, int? reminderMinutes) async {
    final index = _workouts.indexWhere((w) => w.id == workout.id);
    if (index == -1) return;

    _workouts[index] = reminderMinutes == null
        ? _workouts[index].copyWith(clearReminder: true)
        : _workouts[index].copyWith(reminderMinutes: reminderMinutes);
    await _saveWorkouts();
    await _syncReminders(_workouts[index]);
    notifyListeners();
  }

  Future<void> _syncReminders(Workout workout) =>
      ReminderScheduler.sync(workout, exerciseFor(workout)?.name);

  Future<void> _cancelReminders(Workout workout) =>
      ReminderScheduler.cancel(workout);

  // ---------------------------------------------------------------------------
  // Activity logs
  // ---------------------------------------------------------------------------

  Future<void> recordLog(
    Workout workout,
    DateTime day,
    double value, {
    required bool completed,
  }) async {
    // Fall back to a neutral placeholder that keeps the workout's own metric
    // and identity instead of misattributing the log to an unrelated exercise.
    final exercise = exerciseFor(workout) ?? workout.fallbackExercise;
    final key = normalizeDay(day);
    final target = workout.totalTarget;
    final clampedValue = target > 0
        ? value.clamp(0.0, target).toDouble()
        : value.clamp(0.0, double.infinity).toDouble();

    final existingIndex = _logs.indexWhere(
      (l) => l.workoutId == workout.id && sameDay(l.date, key),
    );

    final entry = ActivityLog(
      id: existingIndex != -1 ? _logs[existingIndex].id : _newId('log_'),
      workoutId: workout.id,
      exerciseId: exercise.id,
      name: exercise.name,
      metric: workout.metric,
      target: workout.target,
      sets: workout.sets,
      value: clampedValue,
      completed: completed,
      date: key,
    );

    if (existingIndex != -1) {
      _logs[existingIndex] = entry;
    } else {
      _logs.add(entry);
    }

    await _saveLogs();
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // Statistics
  // ---------------------------------------------------------------------------

  /// Builds a summary of the workouts scheduled for [day], used by the share
  /// feature to render a share card.
  TodaySummary todaySummary(DateTime day) => WorkoutStatistics.todaySummary(
    workouts: _workouts,
    logs: _logs,
    exercises: allExercises,
    profileName: profileName,
    day: day,
  );

  /// Number of completed activities per day (for the contribution heatmap).
  Map<DateTime, int> heatmapData() => WorkoutStatistics.heatmapData(_logs);

  double get totalDistanceKm => WorkoutStatistics.totalDistanceKm(_logs);

  int get loggedCount => _logs.length;

  int get completedCount => WorkoutStatistics.completedCount(_logs);

  int currentStreak() => WorkoutStatistics.currentStreak(_logs, DateTime.now());

  // ---------------------------------------------------------------------------
  // Profile / reset
  // ---------------------------------------------------------------------------

  Future<void> setProfileName(String name) async {
    await storage.setProfileName(name.trim());
    notifyListeners();
  }

  Future<void> setProfileBody({
    double? weight,
    double? height,
    double? waist,
  }) async {
    await storage.setProfileBody(weight: weight, height: height, waist: waist);
    notifyListeners();
  }

  /// Saves the details collected during onboarding and flags it complete.
  Future<void> completeOnboarding({
    String? name,
    double? weight,
    double? height,
    double? waist,
  }) async {
    if (name != null && name.trim().isNotEmpty) {
      await storage.setProfileName(name.trim());
    }
    // Only touch the body metrics when the user actually provided something,
    // so a skipped onboarding does not wipe the dummy profile in dev/staging.
    if (weight != null || height != null || waist != null) {
      await storage.setProfileBody(
        weight: weight,
        height: height,
        waist: waist,
      );
    }
    await storage.markOnboardingDone();
    notifyListeners();
  }

  /// Flags the first-time interactive feature tour as completed/skipped so it
  /// is not shown again on subsequent launches.
  Future<void> markFeatureTourDone() async {
    await storage.markFeatureTourDone();
    notifyListeners();
  }

  /// Replaces all current data with the given typed backup [entries] and
  /// re-schedules any workout reminders found in the restored data.
  Future<void> importData(List<Map<String, dynamic>> entries) async {
    for (final w in _workouts) {
      await _cancelReminders(w);
    }
    await storage.replaceAll(entries);
    _reload();
    for (final w in _workouts) {
      await _syncReminders(w);
    }
    notifyListeners();
  }

  Future<void> resetAllData() async {
    for (final w in _workouts) {
      await _cancelReminders(w);
    }

    // Preserve non-workout preferences (music/sound) so "delete all data"
    // only clears the user's workout & profile data, not their app settings.
    final musicEnabled = storage.musicEnabled;
    final soundEffectsEnabled = storage.soundEffectsEnabled;
    final musicVolume = storage.musicVolume;
    final sfxVolume = storage.sfxVolume;

    _customExercises.clear();
    _workouts.clear();
    _logs.clear();
    await storage.clear();
    await storage.init();
    await storage.setMusicEnabled(musicEnabled);
    await storage.setSoundEffectsEnabled(soundEffectsEnabled);
    await storage.setMusicVolume(musicVolume);
    await storage.setSfxVolume(sfxVolume);
    await storage.markOnboardingDone();
    await storage.setProfileCreatedAt(DateTime.now());

    // Mark dummy data as already seeded WITHOUT re-seeding it, so a reset
    // leaves a clean slate and never resurrects items the user deleted.
    await storage.markDummySeeded();
    _reload();
    notifyListeners();
  }

  /// Backfills the profile creation date once, using the earliest workout's
  /// [Workout.createdAt] as a best-effort proxy for existing users.
  Future<void> _backfillProfileCreatedAt() async {
    if (storage.profileCreatedAt != null) return;
    DateTime? earliest;
    for (final w in _workouts) {
      if (earliest == null || w.createdAt.isBefore(earliest)) {
        earliest = w.createdAt;
      }
    }
    await storage.setProfileCreatedAt(earliest ?? DateTime.now());
  }
}
