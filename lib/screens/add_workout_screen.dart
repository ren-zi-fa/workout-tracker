import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:material_ui/material_ui.dart';

import '../data/exercise_library.dart';
import '../models/exercise.dart';
import '../models/workout.dart';
import '../services/sound_service.dart';
import '../theme/app_colors.dart';
import '../utils/formatters.dart';
import '../utils/workout_validation.dart';
import '../widgets/app_notification.dart';
import '../widgets/app_scope.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/custom_exercise_form.dart';
import '../widgets/exercise_illustration.dart';
import '../widgets/exercise_library_picker.dart';
import '../widgets/section_header.dart';
import '../widgets/workout_mode_selector.dart';
import '../widgets/workout_schedule_form.dart';

/// Add a new workout (from the library or a custom exercise) or edit an
/// existing one.
class AddWorkoutScreen extends StatefulWidget {
  /// When provided, the screen edits this workout instead of creating.
  final Workout? workout;

  const AddWorkoutScreen({super.key, this.workout});

  @override
  State<AddWorkoutScreen> createState() => _AddWorkoutScreenState();
}

class _AddWorkoutScreenState extends State<AddWorkoutScreen> {
  late final bool _isEdit = widget.workout != null;

  // 0 = body-weight library, 1 = gym library, 2 = recovery library,
  // 3 = custom.
  int _mode = 0;

  bool get _isLibraryMode => _mode == 0 || _mode == 1 || _mode == 2;

  /// The exercises shown for the active library mode.
  List<Exercise> get _modeExercises => switch (_mode) {
    0 => ExerciseLibrary.bodyweight,
    1 => ExerciseLibrary.gym,
    2 => ExerciseLibrary.recovery,
    _ => const [],
  };

  String? _selectedExerciseId;
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _targetController = TextEditingController();
  final TextEditingController _setsController = TextEditingController();

  WorkoutMetric _customMetric = WorkoutMetric.reps;

  /// The day this workout is scheduled for (defaults to tomorrow).
  late DateTime _date;

  @override
  void initState() {
    super.initState();
    final workout = widget.workout;
    if (workout != null) {
      final repo = AppScope.read(context);
      final exercise = repo.exerciseFor(workout);
      _targetController.text = workout.metric.formatValue(workout.target);
      _setsController.text = '${workout.sets ?? 3}';
      _date = normalizeDay(workout.date);
      if (exercise != null && exercise.isCustom) {
        _mode = 3;
        _nameController.text = exercise.name;
        _customMetric = workout.metric;
      } else if (exercise != null && ExerciseLibrary.isGym(exercise.id)) {
        _mode = 1;
        _selectedExerciseId = exercise.id;
      } else if (exercise != null && ExerciseLibrary.isRecovery(exercise.id)) {
        _mode = 2;
        _selectedExerciseId = exercise.id;
      } else {
        _mode = 0;
        _selectedExerciseId =
            exercise?.id ?? ExerciseLibrary.bodyweight.first.id;
      }
    } else {
      final first = ExerciseLibrary.bodyweight.first;
      _selectedExerciseId = first.id;
      _targetController.text = first.metric.formatValue(first.defaultTarget);
      _setsController.text = '${first.defaultSets ?? 3}';
      _date = normalizeDay(DateTime.now().add(const Duration(days: 1)));
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _targetController.dispose();
    _setsController.dispose();
    super.dispose();
  }

  Exercise get _selectedExercise {
    if (_isLibraryMode && _selectedExerciseId != null) {
      return ExerciseLibrary.byId(_selectedExerciseId!);
    }
    return ExerciseLibrary.bodyweight.first;
  }

  WorkoutMetric get _effectiveMetric =>
      _isLibraryMode ? _selectedExercise.metric : _customMetric;

  bool get _isReps => _effectiveMetric == WorkoutMetric.reps;

  String get _dateLabel {
    final today = normalizeDay(DateTime.now());
    final tomorrow = today.add(const Duration(days: 1));
    if (_date == tomorrow) return 'Besok';
    if (_date == today) return 'Hari ini';
    return formatDateLong(_date);
  }

  void _onSelectExercise(Exercise exercise) {
    SoundService.instance.select();
    setState(() {
      _selectedExerciseId = exercise.id;
      _targetController.text = exercise.metric.formatValue(
        exercise.defaultTarget,
      );
      _setsController.text = '${exercise.defaultSets ?? 3}';
    });
  }

  void _onMetricChanged(WorkoutMetric metric) {
    SoundService.instance.tap();
    setState(() => _customMetric = metric);
  }

  Future<void> _pickDate() async {
    SoundService.instance.schedule();
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: normalizeDay(DateTime.now()),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      helpText: 'Pilih tanggal latihan',
      cancelText: 'Batal',
      confirmText: 'Pilih',
    );
    if (picked != null) {
      setState(() => _date = normalizeDay(picked));
    }
  }

  Future<void> _save() async {
    final repo = AppScope.of(context);
    final name = _nameController.text.trim();
    final target = double.tryParse(_targetController.text.replaceAll(',', '.'));
    final sets = _isReps ? int.tryParse(_setsController.text.trim()) : null;

    final error = validateWorkoutForm(
      isCustom: _mode == 3,
      name: name,
      isReps: _isReps,
      target: target,
      sets: sets,
      metric: _effectiveMetric,
    );
    if (error != null) {
      _toast(error);
      return;
    }

    final workout = widget.workout;
    if (workout == null) {
      // Create.
      if (_isLibraryMode) {
        await repo.addWorkout(
          exerciseId: _selectedExerciseId!,
          metric: _selectedExercise.metric,
          target: target!,
          sets: sets,
          date: _date,
        );
      } else {
        final exercise = await repo.addCustomExercise(
          name: name,
          metric: _customMetric,
          target: target!,
        );
        await repo.addWorkout(
          exerciseId: exercise.id,
          metric: _customMetric,
          target: target,
          sets: sets,
          date: _date,
        );
      }
    } else {
      // Edit.
      if (_mode == 3) {
        await repo.updateCustomExercise(
          workout.exerciseId,
          name: name,
          metric: _customMetric,
        );
      }
      await repo.updateWorkout(
        workout,
        target: target!,
        metric: _effectiveMetric,
        sets: sets,
        clearSets: !_isReps,
        date: _date,
      );
    }

    if (!mounted) return;
    // `true` tells the caller (e.g. the detail screen) that this workout
    // changed and its cached copy is now stale.
    Navigator.of(context).pop(_isEdit);
    SoundService.instance.select();
    AppNotification.show(
      context,
      workout == null ? 'Latihan ditambahkan' : 'Latihan diperbarui',
      type: AppNotificationType.success,
    );
  }

  Future<void> _confirmDelete() async {
    final repo = AppScope.of(context);
    final workout = widget.workout!;
    final exercise = repo.exerciseFor(workout);

    final ok = await showConfirmDialog(
      context,
      title: 'Hapus latihan?',
      message: '"${exercise?.name}" akan dihapus dari rencana Anda.',
      destructive: true,
    );
    if (!ok || !mounted) return;

    SoundService.instance.delete();
    // deleteWorkout also removes the custom exercise once it has no remaining
    // scheduled workouts.
    await repo.deleteWorkout(workout.id);
    if (!mounted) return;
    Navigator.of(context).pop(true);
  }

  void _toast(String message) {
    AppNotification.show(context, message, type: AppNotificationType.warning);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _isEdit ? 'Ubah latihan' : 'Tambah latihan',
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        actions: [
          if (_isEdit)
            IconButton(
              onPressed: _confirmDelete,
              icon: const FaIcon(
                FontAwesomeIcons.trashCan,
                color: AppColors.danger,
              ),
              tooltip: 'Hapus',
            ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          children: [
            if (!_isEdit) ...[
              WorkoutModeSelector(
                mode: _mode,
                onChanged: (mode) {
                  SoundService.instance.tap();
                  setState(() {
                    _mode = mode;
                    if (_isLibraryMode) {
                      final first = _modeExercises.first;
                      _selectedExerciseId = first.id;
                      _targetController.text = first.metric.formatValue(
                        first.defaultTarget,
                      );
                      _setsController.text = '${first.defaultSets ?? 3}';
                    }
                  });
                },
              ),
              const SizedBox(height: 20),
            ],

            if (_isLibraryMode)
              _isEdit
                  ? _ExerciseSummary(exercise: _selectedExercise)
                  : ExerciseLibraryPicker(
                      exercises: _modeExercises,
                      selectedExerciseId: _selectedExerciseId,
                      onSelect: _onSelectExercise,
                    )
            else
              CustomExerciseForm(
                nameController: _nameController,
                metric: _customMetric,
                onMetricChanged: _onMetricChanged,
              ),

            const SizedBox(height: 24),
            WorkoutScheduleForm(
              setsController: _setsController,
              targetController: _targetController,
              isReps: _isReps,
              metric: _effectiveMetric,
              dateLabel: _dateLabel,
              onPickDate: _pickDate,
              isEdit: _isEdit,
              onSave: _save,
            ),
          ],
        ),
      ),
    );
  }
}

/// Read-only exercise row shown when editing: the exercise of an existing
/// workout can't be swapped, only its target, sets and date.
class _ExerciseSummary extends StatelessWidget {
  final Exercise exercise;

  const _ExerciseSummary({required this.exercise});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(
          title: 'Latihan',
          subtitle: 'Latihan yang diubah tidak dapat diganti',
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              ExerciseIllustration(asset: exercise.asset, size: 44),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  exercise.name,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
