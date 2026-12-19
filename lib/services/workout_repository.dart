import 'package:flutter/foundation.dart';

import '../config/app_config.dart';
import '../data/database_seeder.dart';
import '../data/exercise_library.dart';
import '../models/activity_log.dart';
import '../models/exercise.dart';
import '../models/workout.dart';
import '../utils/formatters.dart';
import 'notification_service.dart';
import 'storage_service.dart';

/// Aggregated activity for a single day.
class DaySummary {
  final DateTime day;
  final int logged;
  final int completed;

  const DaySummary({required this.day, required this.logged, required this.completed});
}

/// Single source of truth for all workout data.
///
/// A [ChangeNotifier] that persists to local storage and is consumed through
/// [AppScope] (an InheritedNotifier) so widgets rebuild on change.
class WorkoutRepository extends ChangeNotifier {
  final StorageService storage = StorageService.instance;

  final List<Exercise> _customExercises = [];
  final List<Workout> _workouts = [];
  final List<ActivityLog> _logs = [];

  bool _loaded = false;

  bool get loaded => _loaded;
  String get profileName => storage.profileName ?? 'Alex';
  bool get onboardingDone => storage.onboardingDone;

  double? get profileWeight => storage.profileWeight;
  double? get profileHeight => storage.profileHeight;
  double? get profileWaist => storage.profileWaist;

  /// Estimated size (bytes) of the app's locally persisted data.
  int get storageUsageBytes => storage.dataSizeBytes;

  List<Exercise> get customExercises => List.unmodifiable(_customExercises);
  List<Exercise> get allExercises => [...ExerciseLibrary.predefined, ..._customExercises];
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
    _loaded = true;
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
        storage.readJsonList(storage.exercisesKey).map(Exercise.fromJson),
      );

    var workouts =
        storage.readJsonList(storage.workoutsKey).map(Workout.fromJson).toList();
    var logs =
        storage.readJsonList(storage.logsKey).map(ActivityLog.fromJson).toList();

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

  Future<void> _save() async {
    await storage.writeJsonList(
      storage.exercisesKey,
      _customExercises.map((e) => e.toJson()).toList(),
    );
    await storage.writeJsonList(
      storage.workoutsKey,
      _workouts.map((w) => w.toJson()).toList(),
    );
    await storage.writeJsonList(
      storage.logsKey,
      _logs.map((l) => l.toJson()).toList(),
    );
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

  bool isCustomExercise(String id) => exerciseById(id)?.isCustom ?? false;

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
    await _save();
    notifyListeners();
    return exercise;
  }

  Future<void> updateCustomExercise(String id, {String? name, WorkoutMetric? metric}) async {
    final index = _customExercises.indexWhere((e) => e.id == id);
    if (index == -1) return;
    final current = _customExercises[index];
    _customExercises[index] = current.copyWith(
      name: name ?? current.name,
      metric: metric ?? current.metric,
    );
    await _save();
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
    await _save();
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
    await _save();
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
    if (removed != null) await _cancelReminders(removed);
    await _save();
    notifyListeners();
  }

  List<Workout> workoutsForDay(DateTime day) =>
      _workouts.where((w) => w.onDay(day)).toList();

  ActivityLog? logFor(String workoutId, DateTime day) {
    final key = normalizeDay(day);
    for (final l in _logs) {
      if (l.workoutId == workoutId && _sameDay(l.date, key)) return l;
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
    await _save();
    await _syncReminders(_workouts[index]);
    notifyListeners();
  }

  Future<void> _syncReminders(Workout workout) async {
    await _cancelReminders(workout);

    final minutes = workout.reminderMinutes;
    if (minutes == null) return;

    final exercise = exerciseFor(workout);
    final hour = minutes ~/ 60;
    final minute = minutes % 60;
    final title = 'Pengingat Latihan';
    final body = '${exercise?.name ?? 'Latihan'} — saatnya bergerak!';

    await NotificationService.instance.scheduleReminder(
      id: _reminderId(workout.id),
      title: title,
      body: body,
      date: workout.date,
      hour: hour,
      minute: minute,
    );
  }

  Future<void> _cancelReminders(Workout workout) async {
    await NotificationService.instance.cancel(_reminderId(workout.id));
  }

  static int _reminderId(String workoutId) =>
      workoutId.hashCode & 0x0FFFFFFF;

  // ---------------------------------------------------------------------------
  // Activity logs
  // ---------------------------------------------------------------------------

  Future<void> recordLog(
    Workout workout,
    DateTime day,
    double value, {
    required bool completed,
  }) async {
    final exercise = exerciseFor(workout) ?? ExerciseLibrary.predefined.first;
    final key = normalizeDay(day);

    final existingIndex =
        _logs.indexWhere((l) => l.workoutId == workout.id && _sameDay(l.date, key));

    final entry = ActivityLog(
      id: existingIndex != -1 ? _logs[existingIndex].id : _newId('log_'),
      workoutId: workout.id,
      exerciseId: exercise.id,
      name: exercise.name,
      metric: workout.metric,
      target: workout.target,
      sets: workout.sets,
      value: value,
      completed: completed,
      date: key,
    );

    if (existingIndex != -1) {
      _logs[existingIndex] = entry;
    } else {
      _logs.add(entry);
    }

    await _save();
    notifyListeners();
  }

  Future<void> deleteLog(String id) async {
    _logs.removeWhere((l) => l.id == id);
    await _save();
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // Statistics
  // ---------------------------------------------------------------------------

  /// Number of completed activities per day (for the contribution heatmap).
  Map<DateTime, int> heatmapData() {
    final map = <DateTime, int>{};
    for (final l in _logs) {
      if (!l.completed) continue;
      final key = normalizeDay(l.date);
      map[key] = (map[key] ?? 0) + 1;
    }
    return map;
  }

  int get totalReps {
    var sum = 0;
    for (final l in _logs) {
      if (l.metric == WorkoutMetric.reps) sum += l.value.round();
    }
    return sum;
  }

  double get totalDistanceKm {
    var sum = 0.0;
    for (final l in _logs) {
      if (l.metric == WorkoutMetric.kilometers) sum += l.value;
    }
    return double.parse(sum.toStringAsFixed(1));
  }

  int get totalDurationSeconds {
    var sum = 0;
    for (final l in _logs) {
      if (l.metric == WorkoutMetric.seconds) sum += l.value.round();
    }
    return sum;
  }

  int get loggedCount => _logs.length;

  int get completedCount => _logs.where((l) => l.completed).length;

  double get completionRate {
    if (_logs.isEmpty) return 0;
    return completedCount / _logs.length;
  }

  int currentStreak() {
    final done = <String>{};
    for (final l in _logs) {
      if (l.completed) done.add(_dayKey(l.date));
    }
    var day = normalizeDay(DateTime.now());
    if (!done.contains(_dayKey(day))) {
      day = day.subtract(const Duration(days: 1));
      if (!done.contains(_dayKey(day))) return 0;
    }
    var streak = 0;
    while (done.contains(_dayKey(day))) {
      streak++;
      day = day.subtract(const Duration(days: 1));
    }
    return streak;
  }

  /// Completed activities per day over the last [days] days (oldest first).
  List<DaySummary> recentDaySummaries(int days) {
    final today = normalizeDay(DateTime.now());
    final result = <DaySummary>[];
    for (var i = days - 1; i >= 0; i--) {
      final day = today.subtract(Duration(days: i));
      var logged = 0;
      var completed = 0;
      for (final l in _logs) {
        if (_sameDay(l.date, day)) {
          logged++;
          if (l.completed) completed++;
        }
      }
      result.add(DaySummary(day: day, logged: logged, completed: completed));
    }
    return result;
  }

  List<ActivityLog> logsOnDay(DateTime day) {
    final key = normalizeDay(day);
    return _logs.where((l) => _sameDay(l.date, key)).toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  List<ActivityLog> logsSortedDesc() {
    final sorted = [..._logs]..sort((a, b) {
        final byDate = b.date.compareTo(a.date);
        if (byDate != 0) return byDate;
        return a.name.compareTo(b.name);
      });
    return sorted;
  }

  /// Sum of completed values for the current month, keyed by metric.
  Map<WorkoutMetric, double> currentMonthTotals() {
    final now = DateTime.now();
    final totals = <WorkoutMetric, double>{
      WorkoutMetric.reps: 0,
      WorkoutMetric.seconds: 0,
      WorkoutMetric.kilometers: 0,
    };
    for (final l in _logs) {
      if (l.date.year != now.year || l.date.month != now.month) continue;
      totals[l.metric] = (totals[l.metric] ?? 0) + l.value;
    }
    return totals;
  }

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
      await storage.setProfileBody(weight: weight, height: height, waist: waist);
    }
    await storage.markOnboardingDone();
    notifyListeners();
  }

  Future<void> resetAllData() async {
    for (final w in _workouts) {
      await _cancelReminders(w);
    }
    _customExercises.clear();
    _workouts.clear();
    _logs.clear();
    await storage.clear();
    await storage.init();
    await storage.markOnboardingDone();

    // Mark dummy data as already seeded WITHOUT re-seeding it, so a reset
    // leaves a clean slate and never resurrects items the user deleted.
    await storage.markDummySeeded();
    _reload();
    notifyListeners();
  }

  static bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  static String _dayKey(DateTime d) => '${d.year}-${d.month}-${d.day}';
}
