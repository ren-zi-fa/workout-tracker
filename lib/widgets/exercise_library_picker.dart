import 'package:material_ui/material_ui.dart';

import '../data/exercise_library.dart';
import '../models/exercise.dart';
import 'exercise_tile.dart';
import 'section_header.dart';

/// The grid of predefined exercises used to pick a workout's exercise.
class ExerciseLibraryPicker extends StatelessWidget {
  final String? selectedExerciseId;
  final void Function(Exercise exercise) onSelect;

  const ExerciseLibraryPicker({
    super.key,
    required this.selectedExerciseId,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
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
              ExerciseTile(
                exercise: e,
                selected: e.id == selectedExerciseId,
                onTap: () => onSelect(e),
              ),
          ],
        ),
      ],
    );
  }
}
