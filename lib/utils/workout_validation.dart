import '../models/exercise.dart';

/// Validates the workout form and returns a user-facing error message, or null
/// when the input is valid.
///
/// Kept as a pure function so the business rules are testable and stay out of
/// the UI layer.
String? validateWorkoutForm({
  required bool isCustom,
  required String name,
  required bool isReps,
  required double? target,
  required int? sets,
  required WorkoutMetric metric,
}) {
  if (isCustom && name.isEmpty) {
    return 'Masukkan nama untuk latihan Anda';
  }
  if (target == null || target <= 0) {
    return isReps
        ? 'Masukkan repetisi yang valid'
        : 'Masukkan target yang valid';
  }
  if (isReps && (sets == null || sets <= 0)) {
    return 'Masukkan jumlah set yang valid';
  }
  // Reject implausible values so a stray keystroke can't store absurd data.
  if (isReps) {
    if (target > 1000) return 'Repetisi terlalu besar (maks 1000)';
    if (sets! > 100) return 'Jumlah set terlalu besar (maks 100)';
  } else {
    final max = metric == WorkoutMetric.kilometers ? 500.0 : 86400.0;
    if (target > max) {
      return 'Target terlalu besar (maks ${metric.formatValue(max)})';
    }
  }
  return null;
}
