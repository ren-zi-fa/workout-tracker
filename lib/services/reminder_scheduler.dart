import '../models/workout.dart';
import 'notification_service.dart';

/// Maps workouts to local notification reminders.
///
/// Encapsulates the notification id derivation and title/body formatting so
/// the repository stays focused on data rather than presentation details.
class ReminderScheduler {
  ReminderScheduler._();

  /// Stable notification id for a workout (a 28-bit non-negative integer).
  static int reminderId(String workoutId) => workoutId.hashCode & 0x0FFFFFFF;

  /// Schedules (or clears, when no reminder time is set) the daily alarm for
  /// [workout].
  static Future<void> sync(Workout workout, String? exerciseName) async {
    await cancel(workout);

    final minutes = workout.reminderMinutes;
    if (minutes == null) return;

    final hour = minutes ~/ 60;
    final minute = minutes % 60;

    await NotificationService.instance.scheduleReminder(
      id: reminderId(workout.id),
      title: 'Pengingat Latihan',
      body: '${exerciseName ?? 'Latihan'} — saatnya bergerak!',
      date: workout.date,
      hour: hour,
      minute: minute,
    );
  }

  /// Cancels any scheduled reminder for [workout].
  static Future<void> cancel(Workout workout) async {
    await NotificationService.instance.cancel(reminderId(workout.id));
  }
}
