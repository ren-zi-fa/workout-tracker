import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:material_ui/material_ui.dart';

import '../models/workout.dart';
import '../services/sound_service.dart';
import '../theme/app_colors.dart';
import '../utils/formatters.dart';
import '../widgets/app_scope.dart';
import '../widgets/reminder.dart';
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
                              ReminderButton(
                                workout: w,
                                onTap: () => showWorkoutReminder(context, w),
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
    repo.recordLog(w, _selected, w.target, completed: true);
  }

  void _openDetail(BuildContext context, Workout w) {
    SoundService.instance.tap();
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => WorkoutDetailScreen(workout: w, day: _selected),
      ),
    );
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
