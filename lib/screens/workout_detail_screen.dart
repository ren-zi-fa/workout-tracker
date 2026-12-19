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
    _exercise = repo.exerciseFor(_workout) ?? ExerciseLibraryFallback.of(_workout);
    final log = repo.logFor(_workout.id, widget.day);
    _value = log?.value ?? 0;
    _completed = log?.completed ?? false;
    _controller = TextEditingController(text: _workout.metric.formatValue(_value));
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

  // Persentase dihitung terhadap target repetisi (mis. "10 rep"), bukan
  // total seluruh set, sehingga menyelesaikan satu "repetisi" sudah 100%.
  double get _progress => _workout.target <= 0
      ? 0.0
      : (_value / _workout.target).clamp(0.0, 1.0).toDouble();

  /// Target dianggap tercapai (100%) saat nilai >= target repetisi.
  bool get _targetReached => _workout.target > 0 && _value >= _workout.target;

  void _adjust(double delta) {
    SoundService.instance.tap();
    setState(() {
      _value = (_value + delta).clamp(0, double.infinity).toDouble();
      _syncController();
    });
  }

  void _onTyped(String text) {
    final v = double.tryParse(text.replaceAll(',', '.'));
    setState(() {
      _value = v ?? 0;
    });
  }

  void _syncController() {
    final next = _workout.metric.formatValue(_value);
    if (_controller.text != next) {
      _controller.text = next;
      _controller.selection =
          TextSelection.collapsed(offset: _controller.text.length);
    }
  }

  Future<void> _save({required bool completed}) async {
    final repo = AppScope.of(context);
    if (completed) {
      SoundService.instance.select();
    } else {
      SoundService.instance.tap();
    }
    await repo.recordLog(_workout, widget.day, _value, completed: completed);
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
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
          children: [
            Center(
              child: Container(
                width: 220,
                height: 220,
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(28),
                ),
                child: Center(
                  child: ExerciseIllustration(
                    asset: _exercise.asset,
                    size: 150,
                    animate: _exercise.hasMovement,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 28),
            Center(
              child: Text(
                'Target: ${_workout.targetLabel}',
                style: textTheme.titleMedium?.copyWith(
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _StepButton(icon: Icons.remove, onTap: () => _adjust(-metric.step)),
                const SizedBox(width: 16),
                SizedBox(
                  width: 110,
                  child: TextField(
                    controller: _controller,
                    textAlign: TextAlign.center,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    style: textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                    decoration: const InputDecoration(
                      isDense: true,
                      contentPadding: EdgeInsets.symmetric(vertical: 12),
                    ),
                    onChanged: _onTyped,
                  ),
                ),
                const SizedBox(width: 16),
                _StepButton(
                  icon: Icons.add,
                  onTap: _targetReached ? null : () => _adjust(metric.step),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Center(
              child: Text(
                metric.unitLabel,
                style: textTheme.bodySmall?.copyWith(color: AppColors.textMuted),
              ),
            ),
            const SizedBox(height: 28),
            ProgressBar(progress: _progress, height: 12),
            const SizedBox(height: 10),
            Center(
              child: Text(
                '$pct% dari target',
                style: textTheme.titleSmall?.copyWith(
                  color: AppColors.accent,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(height: 12),
            if (_completed)
              Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.check, size: 16, color: AppColors.primary),
                      SizedBox(width: 4),
                      Text(
                        'Selesai',
                        style: TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w700,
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
                      foregroundColor: AppColors.primary,
                      side: const BorderSide(color: AppColors.primary),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: const Text('Simpan progres'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: (_completed || !_targetReached)
                        ? null
                        : () => _save(completed: true),
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: Text(_completed ? 'Selesai' : 'Tandai selesai'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StepButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;

  const _StepButton({required this.icon, this.onTap});

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    return InkWell(
      onTap: onTap,
      customBorder: const CircleBorder(),
      child: Container(
        width: 56,
        height: 56,
        decoration: BoxDecoration(
          color: enabled ? AppColors.surface : AppColors.surfaceAlt,
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.surfaceAlt),
        ),
        child: Icon(
          icon,
          color: enabled ? AppColors.primary : AppColors.textMuted,
          size: 28,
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
