import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:material_ui/material_ui.dart';

/// Toggle between the predefined exercise library (0) and a custom exercise (1).
class WorkoutModeSelector extends StatelessWidget {
  final int mode;
  final void Function(int mode) onChanged;

  const WorkoutModeSelector({
    super.key,
    required this.mode,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SegmentedButton<int>(
      segments: const [
        ButtonSegment(
          value: 0,
          label: Text('Body Weight'),
          icon: FaIcon(FontAwesomeIcons.person),
        ),
        ButtonSegment(
          value: 1,
          label: Text('Gym'),
          icon: FaIcon(FontAwesomeIcons.dumbbell),
        ),
        ButtonSegment(
          value: 2,
          label: Text('Kustom'),
          icon: FaIcon(FontAwesomeIcons.circlePlus),
        ),
      ],
      selected: {mode},
      onSelectionChanged: (s) => onChanged(s.first),
    );
  }
}
