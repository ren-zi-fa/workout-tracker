import 'package:material_ui/material_ui.dart';

import '../models/workout.dart';
import '../services/notification_service.dart';
import '../services/sound_service.dart';
import '../theme/app_colors.dart';
import '../utils/formatters.dart';
import 'app_notification.dart';
import 'app_scope.dart';

/// Opens the full reminder flow for [workout]: request permission, offer
/// "ubah/matikan" when a reminder is already set, then pick a time (validated
/// to be in the future) and persist it through the repository.
Future<void> showWorkoutReminder(BuildContext context, Workout workout) async {
  final repo = AppScope.of(context);
  SoundService.instance.schedule();

  final granted = await NotificationService.instance.requestPermission();
  if (!context.mounted) return;
  if (!granted) {
    AppNotification.show(
      context,
      'Notifikasi dinonaktifkan. Aktifkan di pengaturan sistem untuk menerima pengingat.',
      type: AppNotificationType.warning,
    );
    return;
  }

  final current = workout.reminderMinutes;
  if (current != null) {
    final action = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(
                Icons.schedule,
                color: AppColors.textSecondary,
              ),
              title: const Text('Ubah waktu'),
              onTap: () => Navigator.pop(context, 'change'),
            ),
            ListTile(
              leading: const Icon(Icons.alarm_off, color: AppColors.danger),
              title: const Text('Matikan pengingat'),
              onTap: () => Navigator.pop(context, 'off'),
            ),
          ],
        ),
      ),
    );
    if (action == null || !context.mounted) return;
    if (action == 'off') {
      await repo.setWorkoutReminder(workout, null);
      if (context.mounted) {
        AppNotification.show(context, 'Pengingat dimatikan');
      }
      return;
    }
  }

  final minutes = await _pickValidTime(context, workout, current);
  if (minutes == null || !context.mounted) return;

  await repo.setWorkoutReminder(workout, minutes);
  if (context.mounted) {
    AppNotification.show(
      context,
      'Pengingat diatur untuk ${formatTimeOfDay(minutes)}',
      type: AppNotificationType.success,
    );
  }
}

/// Repeatedly prompts for a time until the user cancels or picks a time that
/// is still in the future (rejects past times for today's workout).
Future<int?> _pickValidTime(
  BuildContext context,
  Workout workout,
  int? currentMinutes,
) async {
  final now = DateTime.now();
  var initial = currentMinutes != null
      ? TimeOfDay(hour: currentMinutes ~/ 60, minute: currentMinutes % 60)
      : const TimeOfDay(hour: 7, minute: 0);

  while (true) {
    final picked = await showTimePicker(
      context: context,
      initialTime: initial,
      helpText: 'Pilih waktu pengingat',
      cancelText: 'Batal',
      confirmText: 'Pilih',
    );
    if (picked == null || !context.mounted) return null;

    final scheduled = DateTime(
      workout.date.year,
      workout.date.month,
      workout.date.day,
      picked.hour,
      picked.minute,
    );

    if (!scheduled.isAfter(now)) {
      AppNotification.show(
        context,
        'Waktu sudah berlalu. Pilih waktu yang akan datang.',
        type: AppNotificationType.warning,
      );
      initial = picked;
      // Let the banner be seen before the picker re-opens.
      await Future<void>.delayed(const Duration(milliseconds: 700));
      if (!context.mounted) return null;
      continue;
    }

    return picked.hour * 60 + picked.minute;
  }
}

/// Inline "Atur pengingat" row shown beneath a workout card.
class ReminderButton extends StatelessWidget {
  final Workout workout;
  final VoidCallback onTap;

  const ReminderButton({super.key, required this.workout, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final minutes = workout.reminderMinutes;
    final hasReminder = minutes != null;
    final color = hasReminder ? AppColors.primary : AppColors.textSecondary;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 4, 8, 6),
        child: Row(
          children: [
            Icon(
              hasReminder ? Icons.alarm : Icons.alarm_add_outlined,
              size: 18,
              color: color,
            ),
            const SizedBox(width: 8),
            Text(
              minutes == null
                  ? 'Atur pengingat'
                  : 'Pengingat ${formatTimeOfDay(minutes)}',
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: color, fontWeight: FontWeight.w600),
            ),
            const Spacer(),
            if (hasReminder)
              Icon(Icons.chevron_right, size: 18, color: AppColors.textMuted),
          ],
        ),
      ),
    );
  }
}
