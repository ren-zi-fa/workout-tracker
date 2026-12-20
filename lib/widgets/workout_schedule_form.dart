import 'package:material_ui/material_ui.dart';

import '../models/exercise.dart';
import 'section_header.dart';
import 'workout_date_tile.dart';
import 'workout_submit_button.dart';
import 'workout_target_field.dart';

/// The target, date and submit portion of the workout form.
class WorkoutScheduleForm extends StatelessWidget {
  final TextEditingController setsController;
  final TextEditingController targetController;
  final bool isReps;
  final WorkoutMetric metric;
  final String dateLabel;
  final VoidCallback onPickDate;
  final bool isEdit;
  final VoidCallback onSave;

  const WorkoutScheduleForm({
    super.key,
    required this.setsController,
    required this.targetController,
    required this.isReps,
    required this.metric,
    required this.dateLabel,
    required this.onPickDate,
    required this.isEdit,
    required this.onSave,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionHeader(title: 'Target'),
        const SizedBox(height: 12),
        WorkoutTargetField(
          setsController: setsController,
          targetController: targetController,
          isReps: isReps,
          metric: metric,
        ),
        const SizedBox(height: 24),
        const SectionHeader(
          title: 'Tanggal',
          subtitle: 'Kapan latihan ini dijadwalkan',
        ),
        const SizedBox(height: 12),
        WorkoutDateTile(dateLabel: dateLabel, onTap: onPickDate),
        const SizedBox(height: 32),
        WorkoutSubmitButton(isEdit: isEdit, onSave: onSave),
      ],
    );
  }
}
