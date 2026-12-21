import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:material_ui/material_ui.dart';

import '../models/exercise.dart';
import '../models/workout.dart';
import '../services/sound_service.dart';
import '../theme/app_colors.dart';
import '../widgets/app_notification.dart';
import '../widgets/app_scope.dart';
import '../widgets/exercise_illustration.dart';
import '../widgets/progress_bar.dart';
import 'add_workout_screen.dart';

part 'workout_detail_widgets.dart';

/// Large tracking screen for a single workout.
///
/// Reaching the target never auto-completes: the user must explicitly confirm.
class WorkoutDetailScreen extends StatefulWidget {
  final Workout workout;
  final DateTime day;

  const WorkoutDetailScreen({
    super.key,
    required this.workout,
    required this.day,
  });

  @override
  State<WorkoutDetailScreen> createState() => _WorkoutDetailScreenState();
}

class _WorkoutDetailScreenState extends State<WorkoutDetailScreen> {
  late final Workout _workout = widget.workout;
  late Exercise _exercise;
  late final TextEditingController _controller;
  late double _value;
  late bool _completed;

  @override
  void initState() {
    super.initState();
    final repo = AppScope.read(context);
    _exercise = repo.exerciseFor(_workout) ?? _workout.fallbackExercise;
    final log = repo.logFor(_workout.id, widget.day);
    _value = _fromStored(log?.value ?? 0);
    _completed = log?.completed ?? false;
    _controller = TextEditingController(
      text: _workout.metric.formatValue(_value),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Re-resolve in case the exercise list changed.
    final repo = AppScope.of(context);
    final next = repo.exerciseFor(_workout);
    if (next != null) _exercise = next;
  }

  /// Whether this workout is tracked per set (reps exercises).
  bool get _tracksSets => _workout.tracksSets;

  /// The value saved to the log: sets × reps per set for reps exercises,
  /// otherwise the raw metric value (seconds / km).
  double get _storedValue => _tracksSets ? _value * _workout.target : _value;

  /// The increment/decrement applied by the +/- buttons.
  double get _step => _tracksSets ? 1 : _workout.metric.step;

  /// The unit label shown under the counter ("set", "dtk", or "km").
  String get _unitLabel => _tracksSets ? 'set' : _workout.metric.unitLabel;

  /// The maximum display value the user can log.
  double get _maxValue {
    if (_tracksSets) return _workout.totalSets.toDouble();
    final target = _workout.target;
    return target > 0 ? target : double.infinity;
  }

  /// Converts a stored value (reps / seconds / km) into the display value
  /// (sets for reps exercises, otherwise the raw metric value).
  double _fromStored(double stored) {
    if (_tracksSets) {
      final done = _workout.target > 0 ? (stored / _workout.target).round() : 0;
      final max = _workout.totalSets;
      final clamped = done < 0 ? 0 : (done > max ? max : done);
      return clamped.toDouble();
    }
    final max = _workout.target;
    return (max > 0 ? stored.clamp(0.0, max) : stored).toDouble();
  }

  // Persentase dihitung terhadap total seluruh set (set × rep per set).
  double get _progress {
    final total = _workout.totalTarget;
    return total <= 0 ? 0.0 : (_storedValue / total).clamp(0.0, 1.0).toDouble();
  }

  /// Target dianggap tercapai (100%) saat seluruh set selesai.
  bool get _targetReached {
    final total = _workout.totalTarget;
    return total > 0 && _storedValue >= total;
  }

  void _adjust(double delta) {
    SoundService.instance.tap();
    setState(() {
      _value = (_value + delta).clamp(0.0, _maxValue).toDouble();
      _syncController();
    });
  }

  void _onTyped(String text) {
    final parsed = double.tryParse(text.trim().replaceAll(',', '.'));
    var next = (parsed ?? 0).clamp(0.0, _maxValue).toDouble();
    if (_tracksSets) next = next.roundToDouble();
    setState(() {
      _value = next;
    });
    if (parsed != null && parsed != next) {
      _syncController();
    }
  }

  void _syncController() {
    final next = _workout.metric.formatValue(_value);
    if (_controller.text != next) {
      _controller.text = next;
      _controller.selection = TextSelection.collapsed(
        offset: _controller.text.length,
      );
    }
  }

  Future<void> _save({required bool completed}) async {
    final repo = AppScope.of(context);
    if (completed) {
      SoundService.instance.select();
    } else {
      SoundService.instance.tap();
    }
    final valueToSave = _storedValue;
    await repo.recordLog(
      _workout,
      widget.day,
      valueToSave,
      completed: completed,
    );
    if (!mounted) return;
    if (completed) {
      AppNotification.show(
        context,
        '${_exercise.name} selesai',
        type: AppNotificationType.success,
      );
      Navigator.of(context).pop();
    } else {
      AppNotification.show(
        context,
        'Progres disimpan',
        type: AppNotificationType.success,
      );
    }
  }

  Future<void> _openEdit() async {
    SoundService.instance.tap();
    final changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => AddWorkoutScreen(workout: _workout)),
    );
    // The workout was edited or deleted, so this screen's cached copy is
    // stale; return to the list that reflects the repository state.
    if (changed == true && mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final pct = (_progress * 100).round();

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _exercise.name,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        actions: [
          IconButton(
            onPressed: _openEdit,
            icon: const FaIcon(
              FontAwesomeIcons.penToSquare,
              color: AppColors.greenDeep,
            ),
            tooltip: 'Ubah latihan',
          ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppColors.background,
              AppColors.greenSoft,
              AppColors.greenMist,
            ],
            stops: [0.0, 0.68, 1.0],
          ),
        ),
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
            children: [
              Center(child: _HeroCard(exercise: _exercise)),
              const SizedBox(height: 24),
              Center(child: _TargetPill(targetLabel: _workout.targetLabel)),
              const SizedBox(height: 22),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _StepButton(
                    icon: FontAwesomeIcons.minus,
                    onTap: () => _adjust(-_step),
                  ),
                  const SizedBox(width: 16),
                  SizedBox(
                    width: 116,
                    child: TextField(
                      controller: _controller,
                      textAlign: TextAlign.center,
                      keyboardType: _tracksSets
                          ? TextInputType.number
                          : const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                      style: Theme.of(context).textTheme.headlineMedium
                          ?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimary,
                          ),
                      decoration: InputDecoration(
                        isDense: true,
                        filled: true,
                        fillColor: AppColors.surface,
                        contentPadding: const EdgeInsets.symmetric(
                          vertical: 12,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(18),
                          borderSide: const BorderSide(
                            color: AppColors.greenLight,
                            width: 1.4,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(18),
                          borderSide: const BorderSide(
                            color: AppColors.green,
                            width: 1.8,
                          ),
                        ),
                      ),
                      onChanged: _onTyped,
                    ),
                  ),
                  const SizedBox(width: 16),
                  _StepButton(
                    icon: FontAwesomeIcons.plus,
                    onTap: _targetReached ? null : () => _adjust(_step),
                    primary: true,
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Center(
                child: Text(
                  _unitLabel,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.greenDeep,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(height: 28),
              ProgressBar(
                progress: _progress,
                height: 14,
                color: AppColors.green,
                backgroundColor: AppColors.greenMist,
              ),
              const SizedBox(height: 10),
              Center(
                child: Text(
                  '$pct% dari target',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: AppColors.greenDeep,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              if (_completed) const _CompletedBadge(),
              const SizedBox(height: 32),
              _ActionButtons(
                completed: _completed,
                targetReached: _targetReached,
                onSaveProgress: () => _save(completed: _completed),
                onComplete: () => _save(completed: true),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
