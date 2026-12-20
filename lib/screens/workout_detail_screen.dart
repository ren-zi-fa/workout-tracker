import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:material_ui/material_ui.dart';

import '../models/exercise.dart';
import '../models/workout.dart';
import '../services/sound_service.dart';
import '../theme/app_colors.dart';
import '../widgets/app_scope.dart';
import '../widgets/exercise_illustration.dart';
import '../widgets/progress_bar.dart';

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
    _exercise =
        repo.exerciseFor(_workout) ?? ExerciseLibraryFallback.of(_workout);
    final log = repo.logFor(_workout.id, widget.day);
    _value = (log?.value ?? 0).clamp(0.0, _maxValue).toDouble();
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

  /// The maximum value the user can log: the workout's total target.
  double get _maxValue {
    final target = _workout.totalTarget;
    return target > 0 ? target : double.infinity;
  }

  // Persentase dihitung terhadap target repetisi, bukan total seluruh set.
  double get _progress => _workout.target <= 0
      ? 0.0
      : (_value / _workout.target).clamp(0.0, 1.0).toDouble();

  /// Target dianggap tercapai (100%) saat nilai >= target repetisi.
  bool get _targetReached => _workout.target > 0 && _value >= _workout.target;

  void _adjust(double delta) {
    SoundService.instance.tap();
    setState(() {
      _value = (_value + delta).clamp(0.0, _maxValue).toDouble();
      _syncController();
    });
  }

  void _onTyped(String text) {
    final parsed = double.tryParse(text.trim().replaceAll(',', '.'));
    final next = (parsed ?? 0).clamp(0.0, _maxValue).toDouble();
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
    final valueToSave = _value.clamp(0.0, _maxValue).toDouble();
    await repo.recordLog(
      _workout,
      widget.day,
      valueToSave,
      completed: completed,
    );
    if (!mounted) return;
    if (completed) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.celebration, color: Colors.white, size: 20),
              const SizedBox(width: 8),
              Expanded(child: Text('${_exercise.name} selesai')),
            ],
          ),
        ),
      );
      Navigator.of(context).pop();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Progres disimpan')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final pct = (_progress * 100).round();
    final metric = _workout.metric;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _exercise.name,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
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
              Center(
                child: Container(
                  width: 220,
                  height: 220,
                  clipBehavior: Clip.antiAlias,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [AppColors.surface, AppColors.greenSoft],
                    ),
                    borderRadius: BorderRadius.circular(32),
                    border: Border.all(color: AppColors.cardBorder, width: 1.4),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.green.withValues(alpha: 0.18),
                        blurRadius: 24,
                        offset: const Offset(0, 12),
                      ),
                    ],
                  ),
                  child: Stack(
                    children: [
                      Positioned(
                        top: -36,
                        right: -28,
                        child: Container(
                          width: 110,
                          height: 110,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.green.withValues(alpha: 0.12),
                          ),
                        ),
                      ),
                      Positioned(
                        bottom: -42,
                        left: -32,
                        child: Container(
                          width: 120,
                          height: 120,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.teal.withValues(alpha: 0.10),
                          ),
                        ),
                      ),
                      Center(
                        child: ExerciseIllustration(
                          asset: _exercise.asset,
                          size: 150,
                          animate: _exercise.hasMovement,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.surface.withValues(alpha: 0.86),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.greenLight),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const FaIcon(
                        FontAwesomeIcons.bullseye,
                        size: 14,
                        color: AppColors.greenDeep,
                      ),
                      const SizedBox(width: 7),
                      Text(
                        'Target: ${_workout.targetLabel}',
                        style: textTheme.titleSmall?.copyWith(
                          color: AppColors.greenDeep,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 22),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _StepButton(
                    icon: FontAwesomeIcons.minus,
                    onTap: () => _adjust(-metric.step),
                  ),
                  const SizedBox(width: 16),
                  SizedBox(
                    width: 116,
                    child: TextField(
                      controller: _controller,
                      textAlign: TextAlign.center,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      style: textTheme.headlineMedium?.copyWith(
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
                    onTap: _targetReached ? null : () => _adjust(metric.step),
                    primary: true,
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Center(
                child: Text(
                  metric.unitLabel,
                  style: textTheme.bodySmall?.copyWith(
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
                  style: textTheme.titleSmall?.copyWith(
                    color: AppColors.greenDeep,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              if (_completed)
                Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.greenMist,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.greenLight),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        FaIcon(
                          FontAwesomeIcons.solidCircleCheck,
                          size: 14,
                          color: AppColors.greenDeep,
                        ),
                        SizedBox(width: 6),
                        Text(
                          'Selesai',
                          style: TextStyle(
                            color: AppColors.greenDeep,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              const SizedBox(height: 32),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => _save(completed: _completed),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.greenDeep,
                        backgroundColor: AppColors.surface.withValues(
                          alpha: 0.72,
                        ),
                        side: const BorderSide(
                          color: AppColors.cardBorder,
                          width: 1.4,
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: const Text(
                        'Simpan progres',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton(
                      onPressed: (_completed || !_targetReached)
                          ? null
                          : () => _save(completed: true),
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.greenDeep,
                        foregroundColor: Colors.white,
                        disabledBackgroundColor: AppColors.greenMist,
                        disabledForegroundColor: AppColors.greenDeep,
                        elevation: (_completed || !_targetReached) ? 0 : 2,
                        shadowColor: AppColors.green.withValues(alpha: 0.4),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: Text(
                        _completed ? 'Selesai' : 'Tandai selesai',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StepButton extends StatelessWidget {
  final FaIconData icon;
  final VoidCallback? onTap;
  final bool primary;

  const _StepButton({
    required this.icon,
    required this.onTap,
    this.primary = false,
  });

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    return InkWell(
      onTap: onTap,
      customBorder: const CircleBorder(),
      child: Container(
        width: 56,
        height: 56,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          gradient: enabled
              ? LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: primary
                      ? const [AppColors.green, AppColors.greenDeep]
                      : const [AppColors.surface, AppColors.greenSoft],
                )
              : null,
          color: enabled ? null : AppColors.surfaceAlt,
          shape: BoxShape.circle,
          border: Border.all(
            color: !enabled
                ? AppColors.border
                : primary
                ? AppColors.greenDeep
                : AppColors.cardBorder,
            width: 1.4,
          ),
          boxShadow: enabled
              ? [
                  BoxShadow(
                    color: AppColors.green.withValues(
                      alpha: primary ? 0.30 : 0.14,
                    ),
                    blurRadius: 12,
                    offset: const Offset(0, 6),
                  ),
                ]
              : null,
        ),
        child: FaIcon(
          icon,
          color: !enabled
              ? AppColors.textMuted
              : primary
              ? Colors.white
              : AppColors.greenDeep,
          size: 24,
        ),
      ),
    );
  }
}

/// Fallback exercise used only if the referenced exercise is somehow missing.
class ExerciseLibraryFallback {
  static Exercise of(Workout workout) => Exercise(
    id: workout.exerciseId,
    name: 'Latihan',
    metric: workout.metric,
    defaultTarget: workout.target,
    asset: 'custom',
  );
}
