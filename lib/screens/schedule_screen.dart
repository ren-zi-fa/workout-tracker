import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:material_ui/material_ui.dart';

import '../models/workout.dart';
import '../services/notification_service.dart';
import '../services/sound_service.dart';
import '../theme/app_colors.dart';
import '../utils/formatters.dart';
import '../widgets/app_scope.dart';
import '../widgets/section_header.dart';
import '../widgets/workout_card.dart';
import 'workout_detail_screen.dart';

class ScheduleScreen extends StatefulWidget {
  const ScheduleScreen({super.key});

  @override
  State<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends State<ScheduleScreen> {
  late DateTime _selected;

  @override
  void initState() {
    super.initState();
    _selected = normalizeDay(DateTime.now());
  }

  DateTime get _monday =>
      _selected.subtract(Duration(days: _selected.weekday - 1));

  @override
  Widget build(BuildContext context) {
    final repo = AppScope.of(context);
    final today = normalizeDay(DateTime.now());
    final monday = _monday;
    final weekDays = List.generate(7, (i) => monday.add(Duration(days: i)));
    final workouts = repo.workoutsForDay(_selected);

    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            child: Text(
              'Jadwal',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 74,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              scrollDirection: Axis.horizontal,
              itemCount: 7,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, i) {
                final day = weekDays[i];
                final selected = _sameDay(day, _selected);
                final isToday = _sameDay(day, today);
                final count = repo.workoutsForDay(day).length;
                return _DayChip(
                  day: day,
                  selected: selected,
                  isToday: isToday,
                  count: count,
                  onTap: () {
                    SoundService.instance.schedule();
                    setState(() => _selected = day);
                  },
                );
              },
            ),
          ),
          const SizedBox(height: 20),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: SectionHeader(
              title: weekdayName(_selected),
              subtitle: '${workouts.length} latihan',
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: workouts.isEmpty
                ? const _EmptyDay()
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 96),
                    itemCount: workouts.length,
                    itemBuilder: (context, i) {
                      final w = workouts[i];
                      final exercise = repo.exerciseFor(w);
                      if (exercise == null) return const SizedBox.shrink();
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Dismissible(
                          key: ValueKey(w.id),
                          direction: DismissDirection.endToStart,
                          background: Container(
                            alignment: Alignment.centerRight,
                            padding: const EdgeInsets.only(right: 20),
                            decoration: BoxDecoration(
                              color: AppColors.danger,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Text(
                              'Hapus',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          onDismissed: (_) => _delete(context, w),
                          confirmDismiss: (_) => _confirmDelete(context, w),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              WorkoutCard(
                                workout: w,
                                exercise: exercise,
                                log: repo.logFor(w.id, _selected),
                                onTap: () => _openDetail(context, w),
                                onComplete: () => _complete(context, w),
                              ),
                              _ReminderButton(
                                workout: w,
                                onTap: () => _setReminder(context, w),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  void _delete(BuildContext context, Workout w) {
    final repo = AppScope.of(context);
    final exercise = repo.exerciseFor(w);
    SoundService.instance.delete();
    repo.deleteWorkout(w.id);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${exercise?.name ?? "Latihan"} dihapus')),
    );
  }

  /// Asks for confirmation before a workout is permanently removed.
  Future<bool> _confirmDelete(BuildContext context, Workout w) async {
    final repo = AppScope.of(context);
    final exercise = repo.exerciseFor(w);
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Hapus latihan?'),
        content: Text(
          '"${exercise?.name ?? "Latihan"}" akan dihapus dari rencana Anda.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text(
              'Hapus',
              style: TextStyle(color: AppColors.danger),
            ),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  void _complete(BuildContext context, Workout w) {
    final repo = AppScope.of(context);
    SoundService.instance.select();
    repo.recordLog(w, _selected, w.totalTarget, completed: true);
  }

  void _openDetail(BuildContext context, Workout w) {
    SoundService.instance.tap();
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => WorkoutDetailScreen(workout: w, day: _selected),
      ),
    );
  }

  Future<void> _setReminder(BuildContext context, Workout w) async {
    final repo = AppScope.of(context);
    SoundService.instance.schedule();

    final granted = await NotificationService.instance.requestPermission();
    if (!context.mounted) return;
    if (!granted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Notifikasi dinonaktifkan. Aktifkan di pengaturan sistem untuk menerima pengingat.',
          ),
        ),
      );
      return;
    }

    final current = w.reminderMinutes;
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
                leading: const FaIcon(
                  FontAwesomeIcons.clock,
                  color: AppColors.textSecondary,
                ),
                title: const Text('Ubah waktu'),
                onTap: () => Navigator.pop(context, 'change'),
              ),
              ListTile(
                leading: const FaIcon(
                  FontAwesomeIcons.bellSlash,
                  color: AppColors.danger,
                ),
                title: const Text('Matikan pengingat'),
                onTap: () => Navigator.pop(context, 'off'),
              ),
            ],
          ),
        ),
      );
      if (action == null || !context.mounted) return;
      if (action == 'off') {
        await repo.setWorkoutReminder(w, null);
        if (context.mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text('Pengingat dimatikan')));
        }
        return;
      }
    }

    final picked = await showTimePicker(
      context: context,
      initialTime: current != null
          ? TimeOfDay(hour: current ~/ 60, minute: current % 60)
          : const TimeOfDay(hour: 7, minute: 0),
    );
    if (picked == null || !context.mounted) return;

    final minutes = picked.hour * 60 + picked.minute;
    await repo.setWorkoutReminder(w, minutes);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Pengingat diatur untuk ${formatTimeOfDay(minutes)}'),
        ),
      );
    }
  }

  bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
}

class _DayChip extends StatelessWidget {
  final DateTime day;
  final bool selected;
  final bool isToday;
  final int count;
  final VoidCallback onTap;

  const _DayChip({
    required this.day,
    required this.selected,
    required this.isToday,
    required this.count,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        width: 52,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: selected
                ? const [AppColors.green, AppColors.greenDeep]
                : const [AppColors.surface, AppColors.greenSoft],
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? AppColors.greenDeep : AppColors.cardBorder,
            width: selected ? 1.4 : 1,
          ),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: AppColors.green.withValues(alpha: 0.28),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ]
              : null,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              _weekdayShort(day),
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: selected ? Colors.white : AppColors.greenDeep,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              '${day.day}',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: selected ? Colors.white : AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 2),
            Container(
              width: 5,
              height: 5,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isToday
                    ? (selected ? Colors.white : AppColors.green)
                    : Colors.transparent,
              ),
            ),
            if (count > 0)
              Text(
                '$count',
                style: TextStyle(
                  fontSize: 9,
                  fontWeight: FontWeight.w800,
                  color: selected ? Colors.white : AppColors.greenDeep,
                ),
              ),
          ],
        ),
      ),
    );
  }

  static String _weekdayShort(DateTime d) {
    const labels = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];
    return labels[d.weekday - 1];
  }
}

class _ReminderButton extends StatelessWidget {
  final Workout workout;
  final VoidCallback onTap;

  const _ReminderButton({required this.workout, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final minutes = workout.reminderMinutes;
    final hasReminder = minutes != null;
    final color = hasReminder ? AppColors.greenDeep : AppColors.green;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 4, 8, 6),
        child: Row(
          children: [
            FaIcon(
              hasReminder ? FontAwesomeIcons.solidBell : FontAwesomeIcons.bell,
              size: 18,
              color: color,
            ),
            const SizedBox(width: 8),
            Text(
              hasReminder
                  ? 'Pengingat ${formatTimeOfDay(minutes)}'
                  : 'Atur pengingat',
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: color, fontWeight: FontWeight.w600),
            ),
            const Spacer(),
            if (hasReminder)
              const FaIcon(
                FontAwesomeIcons.chevronRight,
                size: 18,
                color: AppColors.greenDeep,
              ),
          ],
        ),
      ),
    );
  }
}

class _EmptyDay extends StatelessWidget {
  const _EmptyDay();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        child: SizedBox(
          width: double.infinity,
          child: Card(
            clipBehavior: Clip.antiAlias,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
              side: const BorderSide(color: AppColors.cardBorder),
            ),
            child: Ink(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [AppColors.surface, AppColors.greenSoft],
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 72,
                      height: 72,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [AppColors.greenMist, AppColors.greenLight],
                        ),
                        border: Border.all(color: AppColors.green, width: 1.2),
                      ),
                      child: const FaIcon(
                        FontAwesomeIcons.calendarCheck,
                        size: 30,
                        color: AppColors.greenDeep,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      'Tidak ada latihan pada hari ini',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Ketuk + untuk menjadwalkan sesuatu.',
                      style: Theme.of(context).textTheme.bodySmall
                          ?.copyWith(color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
