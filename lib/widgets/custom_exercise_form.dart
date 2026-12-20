import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:material_ui/material_ui.dart';

import '../models/exercise.dart';
import '../theme/app_colors.dart';
import 'section_header.dart';

/// The form for defining a custom exercise (name + measurement metric).
class CustomExerciseForm extends StatelessWidget {
  final TextEditingController nameController;
  final WorkoutMetric metric;
  final void Function(WorkoutMetric) onMetricChanged;

  const CustomExerciseForm({
    super.key,
    required this.nameController,
    required this.metric,
    required this.onMetricChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(title: 'Latihan kustom'),
        const SizedBox(height: 12),
        TextField(
          controller: nameController,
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
          selected: {metric},
          onSelectionChanged: (s) => onMetricChanged(s.first),
        ),
      ],
    );
  }
}
