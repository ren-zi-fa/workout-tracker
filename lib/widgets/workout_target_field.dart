import 'package:material_ui/material_ui.dart';

import '../models/exercise.dart';
import '../theme/app_colors.dart';

/// Target input: either a "sets × reps" pair or a single value field.
class WorkoutTargetField extends StatelessWidget {
  final TextEditingController setsController;
  final TextEditingController targetController;
  final bool isReps;
  final WorkoutMetric metric;

  const WorkoutTargetField({
    super.key,
    required this.setsController,
    required this.targetController,
    required this.isReps,
    required this.metric,
  });

  @override
  Widget build(BuildContext context) {
    if (isReps) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: TextField(
              controller: setsController,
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
              controller: targetController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Repetisi',
                suffixText: 'rep',
              ),
            ),
          ),
        ],
      );
    }

    return TextField(
      controller: targetController,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      decoration: InputDecoration(
        labelText: 'Nilai target',
        suffixText: metric.unitLabel,
      ),
    );
  }
}
