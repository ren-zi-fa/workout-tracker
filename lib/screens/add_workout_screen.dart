import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:material_ui/material_ui.dart';

import '../data/exercise_library.dart';
import '../models/exercise.dart';
import '../models/workout.dart';
import '../services/sound_service.dart';
import '../theme/app_colors.dart';
import '../utils/formatters.dart';
import '../widgets/app_scope.dart';
import '../widgets/exercise_illustration.dart';
import '../widgets/section_header.dart';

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

  // 0 = library, 1 = custom.
  int _mode = 0;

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
        _mode = 1;
        _nameController.text = exercise.name;
        _customMetric = workout.metric;
      } else {
        _mode = 0;
        _selectedExerciseId = exercise?.id ?? ExerciseLibrary.predefined.first.id;
      }
    } else {
      final first = ExerciseLibrary.predefined.first;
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
    if (_mode == 0 && _selectedExerciseId != null) {
      return ExerciseLibrary.byId(_selectedExerciseId!);
    }
    return ExerciseLibrary.predefined.first;
  }

  WorkoutMetric get _effectiveMetric =>
      _mode == 0 ? _selectedExercise.metric : _customMetric;

  bool get _isReps => _effectiveMetric == WorkoutMetric.reps;

  String get _dateLabel {
    final today = normalizeDay(DateTime.now());
    final tomorrow = today.add(const Duration(days: 1));
    if (_date == tomorrow) return 'Besok';
    if (_date == today) return 'Hari ini';
    return formatDateLong(_date);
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

    if (_mode == 1 && name.isEmpty) {
      _toast('Masukkan nama untuk latihan Anda');
      return;
    }
    if (target == null || target <= 0) {
      _toast(_isReps ? 'Masukkan repetisi yang valid' : 'Masukkan target yang valid');
      return;
    }
    if (_isReps && (sets == null || sets <= 0)) {
      _toast('Masukkan jumlah set yang valid');
      return;
    }

    final workout = widget.workout;
    if (workout == null) {
      // Create.
      if (_mode == 0) {
        await repo.addWorkout(
          exerciseId: _selectedExerciseId!,
          metric: _selectedExercise.metric,
          target: target,
          sets: sets,
          date: _date,
        );
      } else {
        final exercise = await repo.addCustomExercise(
          name: name,
          metric: _customMetric,
          target: target,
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
      if (_mode == 1) {
        await repo.updateCustomExercise(
          workout.exerciseId,
          name: name,
          metric: _customMetric,
        );
      }
      await repo.updateWorkout(
        workout,
        target: target,
        metric: _effectiveMetric,
        sets: sets,
        clearSets: !_isReps,
        date: _date,
      );
    }

    if (!mounted) return;
    Navigator.of(context).pop();
    SoundService.instance.select();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(workout == null ? 'Latihan ditambahkan' : 'Latihan diperbarui'),
      ),
    );
  }

  Future<void> _confirmDelete() async {
    final repo = AppScope.of(context);
    final workout = widget.workout!;
    final exercise = repo.exerciseFor(workout);

    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Hapus latihan?'),
        content: Text('"${exercise?.name}" akan dihapus dari rencana Anda.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Hapus', style: TextStyle(color: AppColors.danger)),
          ),
        ],
      ),
    );

    if (ok == true) {
      SoundService.instance.delete();
      await repo.deleteWorkout(workout.id);
      if (exercise != null &&
          exercise.isCustom &&
          !repo.workouts.any((w) => w.exerciseId == exercise.id)) {
        await repo.deleteExercise(exercise.id);
      }
      if (!mounted) return;
      Navigator.of(context).pop();
    }
  }

  void _toast(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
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
              icon: const FaIcon(FontAwesomeIcons.trashCan, color: AppColors.danger),
              tooltip: 'Hapus',
            ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          children: [
            if (!_isEdit) ...[
              SegmentedButton<int>(
                segments: const [
                  ButtonSegment(
                    value: 0,
                    label: Text('Pustaka'),
                    icon: FaIcon(FontAwesomeIcons.tableCells),
                  ),
                  ButtonSegment(
                    value: 1,
                    label: Text('Kustom'),
                    icon: FaIcon(FontAwesomeIcons.circlePlus),
                  ),
                ],
                selected: {_mode},
                onSelectionChanged: (s) {
                  SoundService.instance.tap();
                  setState(() => _mode = s.first);
                },
              ),
              const SizedBox(height: 20),
            ],

            // Exercise section.
            if (_mode == 0) _buildLibraryPicker() else _buildCustomForm(),

            const SizedBox(height: 24),
            const SectionHeader(title: 'Target'),
            const SizedBox(height: 12),
            if (_isReps)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: TextField(
                      controller: _setsController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Jumlah Set',
                        suffixText: 'set',
                      ),
                    ),
                  ),
                  const Padding(
                    padding: EdgeInsets.fromLTRB(12, 18, 12, 0),
                    child: Text(
                      '×',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                  Expanded(
                    child: TextField(
                      controller: _targetController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Repetisi',
                        suffixText: 'rep',
                      ),
                    ),
                  ),
                ],
              )
            else
              TextField(
                controller: _targetController,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(
                  labelText: 'Nilai target',
                  suffixText: _effectiveMetric.unitLabel,
                ),
              ),
            const SizedBox(height: 24),
            SectionHeader(
              title: 'Tanggal',
              subtitle: 'Kapan latihan ini dijadwalkan',
            ),
            const SizedBox(height: 12),
            Card(
              clipBehavior: Clip.antiAlias,
              child: ListTile(
                leading: const FaIcon(FontAwesomeIcons.calendarDay, color: AppColors.primary),
                title: Text(_dateLabel),
                trailing:
                    const FaIcon(FontAwesomeIcons.chevronRight, color: AppColors.textMuted),
                onTap: _pickDate,
              ),
            ),
            const SizedBox(height: 32),
            FilledButton(
              onPressed: _save,
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: Text(_isEdit ? 'Simpan perubahan' : 'Tambah latihan'),
            ),
            const SizedBox(height: 12),
            Text(
              'Tips: Anda dapat mengubah atau menghapus latihan ini nanti dari kartunya.',
              textAlign: TextAlign.center,
              style: textTheme.bodySmall?.copyWith(color: AppColors.textMuted),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLibraryPicker() {
    final exercises = ExerciseLibrary.predefined;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(title: 'Pilih latihan'),
        const SizedBox(height: 12),
        GridView.count(
          crossAxisCount: 3,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: 0.82,
          children: [
            for (final e in exercises)
              _ExerciseTile(
                exercise: e,
                selected: e.id == _selectedExerciseId,
                onTap: () => setState(() {
                  SoundService.instance.select();
                  _selectedExerciseId = e.id;
                  _targetController.text = e.metric.formatValue(e.defaultTarget);
                  _setsController.text = '${e.defaultSets ?? 3}';
                }),
              ),
          ],
        ),
      ],
    );
  }

  Widget _buildCustomForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(title: 'Latihan kustom'),
        const SizedBox(height: 12),
        TextField(
          controller: _nameController,
          decoration: const InputDecoration(
            labelText: 'Nama latihan',
            hintText: 'cth. Wall Sit',
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          'Pengukuran',
          style: TextStyle(color: AppColors.textSecondary),
        ),
        const SizedBox(height: 8),
        SegmentedButton<WorkoutMetric>(
          segments: const [
            ButtonSegment(
              value: WorkoutMetric.reps,
              label: Text('Repetisi'),
              icon: FaIcon(FontAwesomeIcons.repeat),
            ),
            ButtonSegment(
              value: WorkoutMetric.seconds,
              label: Text('Waktu'),
              icon: FaIcon(FontAwesomeIcons.stopwatch),
            ),
            ButtonSegment(
              value: WorkoutMetric.kilometers,
              label: Text('Jarak'),
              icon: FaIcon(FontAwesomeIcons.road),
            ),
          ],
          selected: {_customMetric},
          onSelectionChanged: (s) {
            SoundService.instance.tap();
            setState(() => _customMetric = s.first);
          },
        ),
      ],
    );
  }
}

class _ExerciseTile extends StatelessWidget {
  final Exercise exercise;
  final bool selected;
  final VoidCallback onTap;

  const _ExerciseTile({
    required this.exercise,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.border,
            width: 1.6,
          ),
        ),
        padding: const EdgeInsets.all(8),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ExerciseIllustration(asset: exercise.asset, size: 44),
            const SizedBox(height: 6),
            Text(
              exercise.name,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: selected ? AppColors.primary : AppColors.textSecondary,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
